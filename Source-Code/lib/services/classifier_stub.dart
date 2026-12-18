import 'dart:typed_data';

import '../models/sound_type.dart';
import 'sound_classifier.dart';

/// Web fallback: the bundled TensorFlow Lite model only runs on Android/IO.
/// Live listening is disabled honestly instead of faking detections.
class UnsupportedSoundClassifier implements SoundClassifier {
  const UnsupportedSoundClassifier();

  static const String unsupportedMessage =
      'Live sound detection runs in the Android app using the bundled offline '
      'model. Use Test Mode to explore alerts here.';

  @override
  bool get isSupported => false;

  @override
  bool get isReady => false;

  @override
  Future<void> initialize() async {
    throw const ClassifierUnavailableException(unsupportedMessage);
  }

  @override
  Map<SoundType, double> classify(Float32List samples) {
    throw const ClassifierUnavailableException(unsupportedMessage);
  }

  @override
  void dispose() {}
}

SoundClassifier createSoundClassifier() => const UnsupportedSoundClassifier();
