import 'package:vibration/vibration.dart';

import '../models/sound_category.dart';

/// Vibration side of an alert. Abstract so UI tests can use a fake.
abstract class AlertNotifier {
  Future<void> initialize();

  Future<void> vibrateFor(SoundCategory category);

  Future<void> cancel();
}

/// Fires a distinct, strong vibration pattern for each alert category.
class AlertService implements AlertNotifier {
  bool _hasVibrator = false;

  @override
  Future<void> initialize() async {
    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (_) {
      // Platforms without vibration support simply stay silent.
      _hasVibrator = false;
    }
  }

  @override
  Future<void> vibrateFor(SoundCategory category) async {
    if (!_hasVibrator) return;
    // Pattern is [delay, vibrate, pause, vibrate, ...]; intensity 255 makes
    // each vibration segment as strong as the device allows.
    final intensities = <int>[
      for (var i = 0; i < category.vibrationPattern.length; i++)
        i.isOdd ? 255 : 0,
    ];
    try {
      await Vibration.vibrate(
        pattern: category.vibrationPattern,
        intensities: intensities,
        repeat: 0,
      );
    } catch (_) {
      // Some devices reject custom waveforms; fall back to a plain pattern.
      try {
        await Vibration.vibrate(pattern: category.vibrationPattern, repeat: 0);
      } catch (_) {
        // Nothing else we can do; the visual alert still shows.
      }
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await Vibration.cancel();
    } catch (_) {
      // Ignore: cancelling is best effort.
    }
  }
}
