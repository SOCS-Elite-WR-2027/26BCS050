import '../models/sound_category.dart';

/// A candidate produced by mapping YAMNet scores onto alert categories.
class SoundMatch {
  const SoundMatch({
    required this.category,
    required this.confidence,
    required this.label,
  });

  final SoundCategory category;
  final double confidence;
  final String label;
}

/// Maps AudioSet class scores to the four supported alert categories.
///
/// Pure Dart on purpose: it is unit tested with synthetic score vectors and
/// does not depend on the TFLite runtime.
class SoundMatcher {
  SoundMatcher(this.labels) : _indexByLabel = <String, int>{
    for (var i = 0; i < labels.length; i++) labels[i]: i,
  };

  final List<String> labels;
  final Map<String, int> _indexByLabel;

  int indexOfLabel(String label) => _indexByLabel[label] ?? -1;

  /// Number of AudioSet labels that currently map to a supported category.
  int get mappedLabelCount {
    var count = 0;
    for (final category in SoundCategory.all) {
      for (final label in category.audioSetLabels) {
        if (_indexByLabel.containsKey(label)) count++;
      }
    }
    return count;
  }

  /// Returns the highest scoring supported category, or null when no mapped
  /// class has a positive score.
  SoundMatch? bestMatch(List<double> scores) {
    SoundCategory? bestCategory;
    var bestScore = 0.0;
    var bestLabel = '';

    for (final category in SoundCategory.all) {
      for (final label in category.audioSetLabels) {
        final index = _indexByLabel[label];
        if (index == null || index < 0 || index >= scores.length) continue;
        final score = scores[index];
        if (score > bestScore) {
          bestScore = score;
          bestCategory = category;
          bestLabel = label;
        }
      }
    }

    if (bestCategory == null) return null;
    return SoundMatch(
      category: bestCategory,
      confidence: bestScore,
      label: bestLabel,
    );
  }
}
