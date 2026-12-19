import 'sound_category.dart';

/// A single recognised sound, either real or a clearly-labelled test preview.
class SoundDetection {
  const SoundDetection({
    required this.category,
    required this.confidence,
    required this.timestamp,
    this.matchedLabel = '',
    this.isTest = false,
  });

  final SoundCategory category;

  /// YAMNet confidence, 0..1.
  final double confidence;
  final DateTime timestamp;

  /// The AudioSet class that produced the score (useful for diagnostics).
  final String matchedLabel;

  /// Test previews are never written to history.
  final bool isTest;

  int get confidencePercent => (confidence.clamp(0.0, 1.0) * 100).round();
}
