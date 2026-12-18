import '../models/app_settings.dart';
import '../models/sound_type.dart';

/// A confirmed sound detection produced by the [DetectionEngine].
class DetectionResult {
  const DetectionResult({
    required this.sound,
    required this.confidence,
    required this.timestamp,
  });

  final SoundType sound;
  final double confidence;
  final DateTime timestamp;
}

/// Pure-Dart detection filter: threshold + consecutive frames + cooldown.
///
/// Requiring [requiredConsecutive] windows above [threshold] avoids one-off
/// false positives, and [cooldown] stops the same sound from re-alerting
/// repeatedly while it continues.
class DetectionEngine {
  DetectionEngine({
    required this.threshold,
    this.requiredConsecutive = 2,
    this.cooldown = const Duration(seconds: 12),
    this.globalCooldown = const Duration(seconds: 3),
    this.minRms = 0.003,
  });

  factory DetectionEngine.fromSensitivity(DetectionSensitivity sensitivity) {
    return DetectionEngine(
      threshold: sensitivity.threshold,
      requiredConsecutive: sensitivity.requiredConsecutive,
    );
  }

  final double threshold;
  final int requiredConsecutive;
  final Duration cooldown;
  final Duration globalCooldown;

  /// Windows quieter than this RMS are treated as silence.
  final double minRms;

  final Map<SoundType, int> _consecutive = {};
  final Map<SoundType, DateTime> _lastAlert = {};
  DateTime? _lastGlobalAlert;

  /// Feeds one analysis window. Returns a detection when a sound is confirmed
  /// and not cooling down; otherwise returns null.
  DetectionResult? process({
    required Map<SoundType, double> scores,
    required double rms,
    required DateTime now,
  }) {
    if (rms < minRms) {
      _consecutive.clear();
      return null;
    }

    DetectionResult? candidate;
    var bestScore = 0.0;

    for (final type in SoundType.values) {
      final score = (scores[type] ?? 0.0).clamp(0.0, 1.0).toDouble();
      if (score >= threshold) {
        final count = (_consecutive[type] ?? 0) + 1;
        _consecutive[type] = count;
        if (count >= requiredConsecutive) {
          final last = _lastAlert[type];
          final coolingDown =
              last != null && now.difference(last) < cooldown;
          if (!coolingDown && score > bestScore) {
            bestScore = score;
            candidate = DetectionResult(
              sound: type,
              confidence: score,
              timestamp: now,
            );
          }
        }
      } else {
        _consecutive[type] = 0;
      }
    }

    if (candidate == null) return null;

    final lastGlobal = _lastGlobalAlert;
    if (lastGlobal != null && now.difference(lastGlobal) < globalCooldown) {
      return null;
    }

    _lastAlert[candidate.sound] = now;
    _lastGlobalAlert = now;
    _consecutive[candidate.sound] = 0;
    return candidate;
  }

  void reset() {
    _consecutive.clear();
    _lastAlert.clear();
    _lastGlobalAlert = null;
  }
}
