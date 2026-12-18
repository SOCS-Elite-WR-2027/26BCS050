import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:record/record.dart';

import 'detection_engine.dart';
import 'sound_classifier.dart';

/// User-facing audio monitoring error.
class AudioMonitorException implements Exception {
  const AudioMonitorException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Streams 16 kHz mono PCM from the microphone into an in-memory buffer,
/// classifies overlapping windows with the offline [SoundClassifier] and emits
/// confirmed detections. Audio is never written to disk or uploaded.
class AudioMonitor {
  AudioMonitor({
    required this.classifier,
    required DetectionEngine engine,
    required this.onDetection,
    required this.onLevel,
    required this.onError,
  }) : _engine = engine; // ignore: prefer_initializing_formals

  static const int sampleRate = 16000;
  static const int windowSamples = 15600;
  static const int hopSamples = 7800;
  static const int _maxBufferSamples = windowSamples * 4;

  final SoundClassifier classifier;
  final void Function(DetectionResult result) onDetection;

  /// Normalised microphone level (0..1) for the UI meter.
  final void Function(double level) onLevel;
  final void Function(String message) onError;

  DetectionEngine _engine;
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _subscription;
  final List<double> _buffer = <double>[];
  bool _running = false;
  bool _inferring = false;
  bool _disposed = false;
  int _chunkCount = 0;

  bool get isRunning => _running;

  set engine(DetectionEngine engine) {
    _engine = engine;
    _engine.reset();
  }

  /// Loads the model, checks microphone permission and starts streaming.
  /// Throws [AudioMonitorException] with a readable message on failure.
  Future<void> start() async {
    if (_disposed) {
      throw const AudioMonitorException('Audio monitor is no longer available.');
    }
    if (_running) return;

    if (!classifier.isSupported) {
      throw const AudioMonitorException(
        'Live sound detection runs in the Android app using the bundled '
        'offline model. Use Test Mode to explore alerts here.',
      );
    }

    try {
      if (!classifier.isReady) {
        await classifier.initialize();
      }
    } on ClassifierUnavailableException catch (error) {
      throw AudioMonitorException(error.message);
    } catch (error) {
      throw AudioMonitorException(
        'Could not load the offline sound model: $error',
      );
    }

    bool hasPermission;
    try {
      hasPermission = await _recorder.hasPermission();
    } catch (error) {
      throw AudioMonitorException(
        'Could not check microphone permission: $error',
      );
    }
    if (!hasPermission) {
      throw const AudioMonitorException(
        'Microphone permission is required to listen for sounds. '
        'Allow microphone access in Android Settings > Apps > '
        'SafeAlert Deaf > Permissions, then try again.',
      );
    }

    try {
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: sampleRate,
          numChannels: 1,
          autoGain: false,
          echoCancel: false,
          noiseSuppress: false,
        ),
      );
      _buffer.clear();
      _engine.reset();
      _chunkCount = 0;
      _running = true;
      _subscription = stream.listen(
        _onChunk,
        onError: (Object error) {
          _handleStreamError(error);
        },
        cancelOnError: false,
      );
    } catch (error) {
      _running = false;
      throw AudioMonitorException('Could not start the microphone: $error');
    }
  }

  Future<void> stop() async {
    _running = false;
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) {
      try {
        await subscription.cancel();
      } catch (_) {}
    }
    try {
      await _recorder.stop();
    } catch (_) {}
    _buffer.clear();
    onLevel(0);
  }

  Future<void> dispose() async {
    _disposed = true;
    await stop();
    try {
      await _recorder.dispose();
    } catch (_) {}
  }

  void _handleStreamError(Object error) {
    if (!_running) return;
    _running = false;
    onLevel(0);
    onError('Microphone stream stopped unexpectedly: $error');
  }

  void _onChunk(Uint8List bytes) {
    if (!_running || _disposed) return;
    final sampleCount = bytes.length ~/ 2;
    if (sampleCount == 0) return;

    double sumSquares = 0;
    for (var i = 0; i < sampleCount; i++) {
      var raw = bytes[i * 2] | (bytes[i * 2 + 1] << 8);
      if (raw >= 0x8000) raw -= 0x10000;
      final sample = raw / 32768.0;
      _buffer.add(sample);
      sumSquares += sample * sample;
    }

    final rms = math.sqrt(sumSquares / sampleCount);
    // Throttle UI level updates a little; keep them responsive but cheap.
    _chunkCount++;
    if (_chunkCount % 2 == 0) {
      onLevel((rms * 9.0).clamp(0.0, 1.0).toDouble());
    }

    if (_buffer.length > _maxBufferSamples) {
      // Inference is falling behind; drop the oldest audio to stay bounded.
      _buffer.removeRange(0, _buffer.length - _maxBufferSamples);
    }
    unawaited(_drainBuffer());
  }

  Future<void> _drainBuffer() async {
    if (_inferring) return;
    _inferring = true;
    try {
      while (_running && !_disposed && _buffer.length >= windowSamples) {
        final window = Float32List.fromList(
          _buffer.sublist(0, windowSamples),
        );
        _buffer.removeRange(0, hopSamples);

        double sumSquares = 0;
        for (final sample in window) {
          sumSquares += sample * sample;
        }
        final rms = math.sqrt(sumSquares / window.length);

        try {
          final scores = classifier.classify(window);
          final result = _engine.process(
            scores: scores,
            rms: rms,
            now: DateTime.now(),
          );
          if (result != null) {
            onDetection(result);
          }
        } on ClassifierUnavailableException catch (error) {
          _running = false;
          onLevel(0);
          onError(error.message);
          break;
        } catch (error) {
          onError('Sound analysis error: $error');
        }

        // Yield so the UI and incoming audio chunks stay responsive.
        await Future<void>.delayed(Duration.zero);
      }
    } finally {
      _inferring = false;
    }
  }
}
