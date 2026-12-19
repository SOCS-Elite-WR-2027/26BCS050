import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_litert/flutter_litert.dart';

/// Abstraction over the YAMNet classifier so the monitor can be tested with a
/// fake implementation.
abstract class SoundClassifier {
  Future<void> load();

  int get windowSamples;

  List<String> get labels;

  bool get isReady;

  /// Runs YAMNet on a normalised mono waveform (-1..1 at 16 kHz) and returns
  /// the 521 AudioSet scores.
  List<double> classify(Float32List waveform);

  Future<void> dispose();
}

/// On-device YAMNet inference using the LiteRT (TensorFlow Lite) runtime.
///
/// The model and its AudioSet label map are bundled assets; nothing leaves the
/// device and no audio is written to disk.
class YamNetClassifier implements SoundClassifier {
  static const String modelAsset = 'assets/models/yamnet.tflite';
  static const String labelsAsset = 'assets/models/yamnet_labels.txt';

  Interpreter? _interpreter;
  List<String> _labels = const <String>[];
  int _windowSamples = 15600;
  int _scoreCount = 521;
  int _inputRank = 1;
  int _outputRank = 2;
  bool _loaded = false;

  static Future<List<String>> loadLabels() async {
    final raw = await rootBundle.loadString(labelsAsset);
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<void> load() async {
    if (_loaded) return;
    _labels = await loadLabels();
    final interpreter = await Interpreter.fromAsset(modelAsset);

    final inputShape = interpreter.getInputTensor(0).shape;
    _inputRank = inputShape.length;
    _windowSamples = inputShape.fold<int>(1, (value, dim) => value * dim);

    final outputShape = interpreter.getOutputTensor(0).shape;
    _outputRank = outputShape.length;
    _scoreCount = outputShape.isEmpty ? 521 : outputShape.last;

    _interpreter = interpreter;
    _loaded = true;
  }

  @override
  bool get isReady => _loaded;

  @override
  int get windowSamples => _windowSamples;

  @override
  List<String> get labels => _labels;

  @override
  List<double> classify(Float32List waveform) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('YAMNet is not loaded yet.');
    }
    final input = _prepareInput(waveform);
    final output = _prepareOutput();
    interpreter.run(input, output);
    return _flattenOutput(output);
  }

  Object _prepareInput(Float32List waveform) {
    final samples = Float32List(_windowSamples);
    final copyCount = waveform.length < _windowSamples
        ? waveform.length
        : _windowSamples;
    // Left-pad short input so the newest audio stays at the end of the window.
    final offset = _windowSamples - copyCount;
    samples.setRange(offset, offset + copyCount, waveform, waveform.length - copyCount);
    if (_inputRank <= 1) return samples;
    return <Float32List>[samples];
  }

  Object _prepareOutput() {
    if (_outputRank <= 1) {
      return List<double>.filled(_scoreCount, 0);
    }
    return <List<double>>[List<double>.filled(_scoreCount, 0)];
  }

  List<double> _flattenOutput(Object output) {
    if (output is List<double>) return output;
    if (output is List<List<double>>) return output.first;
    if (output is List) {
      // Handles nested numeric lists of any depth for the single output tensor.
      final flat = <double>[];
      void visit(Object? value) {
        if (value is num) {
          flat.add(value.toDouble());
        } else if (value is List) {
          for (final item in value) {
            visit(item);
          }
        }
      }

      visit(output);
      return flat;
    }
    throw StateError('Unexpected YAMNet output type: ${output.runtimeType}');
  }

  @override
  Future<void> dispose() async {
    _interpreter?.close();
    _interpreter = null;
    _loaded = false;
  }
}
