import 'dart:typed_data';

import '../models/sound_type.dart';

/// Thrown when the on-device classifier cannot be loaded or used.
class ClassifierUnavailableException implements Exception {
  const ClassifierUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Offline audio classifier contract.
abstract class SoundClassifier {
  /// Whether this platform supports live on-device classification.
  bool get isSupported;

  /// Whether the model has been loaded and is ready to classify.
  bool get isReady;

  /// Loads the bundled model. Safe to call more than once.
  Future<void> initialize();

  /// Classifies one mono 16 kHz float window (samples in [-1, 1]) and returns
  /// the best score per supported [SoundType].
  Map<SoundType, double> classify(Float32List samples);

  void dispose();
}
