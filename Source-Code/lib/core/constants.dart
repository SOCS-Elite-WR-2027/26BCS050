/// App-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'SafeAlert Deaf';
  static const String version = '2.0.0';

  /// Audio format expected by the bundled YAMNet model.
  static const int sampleRate = 16000;

  /// YAMNet's fixed input length (0.975 s at 16 kHz).
  static const int windowSamples = 15600;

  /// Run inference at most once per second of new audio.
  static const int hopSamples = 16000;

  static const int maxHistoryEntries = 200;

  static const String disclaimer =
      'SafeAlert Deaf is an assistive prototype. It is not a replacement for '
      'certified emergency alert systems, smoke alarms, or emergency services. '
      'Always keep approved alarms and a charged phone.';
}
