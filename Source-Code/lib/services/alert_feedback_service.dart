import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import '../models/app_settings.dart';
import '../models/sound_type.dart';

/// Drives repeating vibration patterns for alerts and stops them on dismiss.
class AlertFeedbackService {
  static const List<int> strongPattern = <int>[0, 800, 300, 800, 300, 1200];
  static const List<int> strongIntensities = <int>[0, 255, 0, 255, 0, 255];
  static const List<int> normalPattern = <int>[0, 450, 250, 450];
  static const List<int> normalIntensities = <int>[0, 150, 0, 150];

  /// Starts the repeating vibration pattern according to [settings].
  Future<void> start({
    required AppSettings settings,
    required SoundType sound,
  }) async {
    await stop();
    if (!settings.vibrationEnabled) return;

    final pattern =
        settings.strongVibration ? strongPattern : normalPattern;
    final intensities =
        settings.strongVibration ? strongIntensities : normalIntensities;

    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        try {
          await Vibration.vibrate(
            pattern: pattern,
            intensities: intensities,
            repeat: 0,
          );
        } catch (_) {
          await Vibration.vibrate(pattern: pattern, repeat: 0);
        }
      } else {
        await HapticFeedback.heavyImpact();
      }
    } catch (_) {
      // Vibration is best-effort (e.g. web preview or devices without a
      // vibrator); fall back to a haptic tap and never crash the alert.
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {}
    }
  }

  Future<void> stop() async {
    try {
      await Vibration.cancel();
    } catch (_) {}
  }
}
