import 'sound_classifier.dart';
import 'classifier_stub.dart' if (dart.library.io) 'classifier_io.dart' as impl;

/// Returns the platform-appropriate classifier: YAMNet on Android/desktop IO,
/// an explicit unsupported stub on the web preview.
SoundClassifier createSoundClassifier() => impl.createSoundClassifier();
