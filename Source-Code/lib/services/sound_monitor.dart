import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

import '../core/constants.dart';
import '../models/sound_detection.dart';
import 'alert_gate.dart';
import 'audio_window_buffer.dart';
import 'sound_matcher.dart';
import 'yamnet_classifier.dart';

typedef SoundDetectionCallback = void Function(SoundDetection detection);
typedef LevelCallback = void Function(double level);
typedef MonitorErrorCallback = void Function(String message);

/// Thrown when the microphone permission was denied.
class MonitorPermissionException implements Exception {
  const MonitorPermissionException();

  @override
  String toString() =>
      'Microphone permission is required to listen for sounds.';
}

/// Captures microphone audio, runs YAMNet on sliding windows and emits
/// detections that pass the sensitivity threshold and cooldown gate.
class SoundMonitor {
  SoundMonitor({
    required this.classifier,
    required this.matcher,
    required this.gate,
    AudioRecorder Function()? recorderFactory,
    DateTime Function()? clock,
  }) : _recorderFactory = recorderFactory ?? AudioRecorder.new,
       _clock = clock ?? DateTime.now;

  final SoundClassifier classifier;
  final SoundMatcher matcher;
  final AlertGate gate;
  final AudioRecorder Function() _recorderFactory;
  final DateTime Function() _clock;

  AudioWindowBuffer? _buffer;
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _subscription;

  SoundDetectionCallback? _onDetection;
  LevelCallback? _onLevel;
  MonitorErrorCallback? _onError;
  double Function()? _threshold;

  bool get isRunning => _subscription != null;

  int get windowSamples => classifier.windowSamples;

  Future<void> start({
    required double Function() threshold,
    required SoundDetectionCallback onDetection,
    required LevelCallback onLevel,
    required MonitorErrorCallback onError,
  }) async {
    if (isRunning) return;
    _threshold = threshold;
    _onDetection = onDetection;
    _onLevel = onLevel;
    _onError = onError;

    await classifier.load();
    _buffer = AudioWindowBuffer(
      windowSamples: classifier.windowSamples,
      hopSamples: AppConstants.hopSamples,
    );

    final recorder = _recorderFactory();
    _recorder = recorder;
    if (!await recorder.hasPermission()) {
      await recorder.dispose();
      _recorder = null;
      throw const MonitorPermissionException();
    }

    try {
      final stream = await recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: AppConstants.sampleRate,
          numChannels: 1,
          echoCancel: false,
          noiseSuppress: false,
          autoGain: false,
          androidConfig: const AndroidRecordConfig(
            audioSource: AndroidAudioSource.mic,
          ),
        ),
      );
      _subscription = stream.listen(
        _handleChunk,
        onError: _handleStreamError,
        cancelOnError: false,
      );
    } catch (error) {
      await recorder.dispose();
      _recorder = null;
      rethrow;
    }
  }

  void _handleChunk(Uint8List chunk) {
    if (_buffer == null) return;
    _onLevel?.call(pcm16Level(chunk));
    _buffer!.addPcm16(chunk);

    final window = _buffer!.takeWindowIfReady();
    if (window == null) return;

    try {
      final scores = classifier.classify(window);
      final match = matcher.bestMatch(scores);
      if (match == null) return;
      final threshold = _threshold?.call() ?? 0.35;
      if (match.confidence < threshold) return;
      if (!gate.tryAlert(match.category.id)) return;
      _onDetection?.call(
        SoundDetection(
          category: match.category,
          confidence: match.confidence,
          timestamp: _clock(),
          matchedLabel: match.label,
        ),
      );
    } catch (error) {
      _onError?.call('Sound recognition failed: $error');
    }
  }

  void _handleStreamError(Object error) {
    _onError?.call('Microphone stream stopped: $error');
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _buffer?.reset();
    final recorder = _recorder;
    _recorder = null;
    if (recorder != null) {
      try {
        await recorder.stop();
      } catch (_) {
        // The stream may already be closed.
      }
      try {
        await recorder.dispose();
      } catch (_) {
        // Ignore disposal errors.
      }
    }
    _onLevel?.call(0);
  }

  Future<void> dispose() async {
    await stop();
    await classifier.dispose();
  }
}
