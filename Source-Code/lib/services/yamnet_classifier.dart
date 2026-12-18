import 'dart:math' as math;
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/sound_type.dart';
import 'sound_classifier.dart';

/// Offline sound classifier backed by the bundled YAMNet TensorFlow Lite model.
///
/// YAMNet takes 15,600 mono float samples at 16 kHz (~0.975 s) in [-1, 1] and
/// outputs 521 AudioSet class scores. Scores are mapped to the four supported
/// [SoundType]s. Inference runs fully on-device; no audio leaves memory.
class YamnetClassifier implements SoundClassifier {
  static const String assetPath = 'assets/models/yamnet.tflite';
  static const int sampleRate = 16000;
  static const int windowSamples = 15600;
  static const int classCount = 521;

  Interpreter? _interpreter;
  dynamic _input;
  dynamic _output;
  bool _ready = false;

  @override
  bool get isSupported => true;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    if (_ready) return;
    try {
      final options = InterpreterOptions()..threads = 2;
      final interpreter =
          await Interpreter.fromAsset(assetPath, options: options);
      final inputShape = interpreter.getInputTensor(0).shape;
      final outputShape = interpreter.getOutputTensor(0).shape;
      if (inputShape.isEmpty || inputShape.last != windowSamples) {
        interpreter.close();
        throw StateError('Unexpected model input shape: $inputShape');
      }
      if (outputShape.isEmpty || outputShape.last != classCount) {
        interpreter.close();
        throw StateError('Unexpected model output shape: $outputShape');
      }

      _input = inputShape.length == 1
          ? List<double>.filled(windowSamples, 0.0)
          : [List<double>.filled(windowSamples, 0.0)];
      _output = outputShape.length == 1
          ? List<double>.filled(classCount, 0.0)
          : [List<double>.filled(classCount, 0.0)];
      _interpreter = interpreter;
      _ready = true;
    } on ClassifierUnavailableException {
      rethrow;
    } catch (error) {
      _ready = false;
      throw ClassifierUnavailableException(
        'Could not load the offline sound model: $error',
      );
    }
  }

  @override
  Map<SoundType, double> classify(Float32List samples) {
    final interpreter = _interpreter;
    if (interpreter == null || !_ready) {
      throw const ClassifierUnavailableException(
        'The offline sound model is not loaded yet.',
      );
    }
    final count = math.min(samples.length, windowSamples);
    if (_input is List<double>) {
      final flat = _input as List<double>;
      for (var i = 0; i < windowSamples; i++) {
        flat[i] = i < count ? samples[i].clamp(-1.0, 1.0).toDouble() : 0.0;
      }
    } else {
      final row = (_input as List)[0] as List<double>;
      for (var i = 0; i < windowSamples; i++) {
        row[i] = i < count ? samples[i].clamp(-1.0, 1.0).toDouble() : 0.0;
      }
    }

    interpreter.run(_input, _output);

    final List<double> scores = _output is List<double>
        ? _output as List<double>
        : ((_output as List)[0] as List).cast<double>();

    final result = <SoundType, double>{};
    for (final type in SoundType.values) {
      var best = 0.0;
      for (final index in type.yamnetIndices) {
        if (index >= 0 && index < scores.length) {
          final value = scores[index];
          if (value.isFinite && value > best) best = value;
        }
      }
      result[type] = best.clamp(0.0, 1.0).toDouble();
    }
    return result;
  }

  @override
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _input = null;
    _output = null;
    _ready = false;
  }
}
