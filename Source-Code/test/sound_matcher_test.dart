import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/sound_category.dart';
import 'package:safealert_deaf/services/sound_matcher.dart';

void main() {
  const labels = <String>[
    'Speech',
    'Fire alarm',
    'Siren',
    'Doorbell',
    'Baby cry, infant cry',
    'Smoke detector, smoke alarm',
  ];

  group('SoundMatcher', () {
    test('maps every supported label', () {
      final matcher = SoundMatcher(labels);
      expect(matcher.mappedLabelCount, 5);
    });

    test('picks the highest scoring category', () {
      final matcher = SoundMatcher(labels);
      final scores = List<double>.filled(labels.length, 0.01);
      scores[3] = 0.81; // Doorbell
      final match = matcher.bestMatch(scores);
      expect(match, isNotNull);
      expect(match!.category, SoundCategory.doorbell);
      expect(match.confidence, closeTo(0.81, 1e-9));
      expect(match.label, 'Doorbell');
    });

    test('uses the strongest label inside a category', () {
      final matcher = SoundMatcher(labels);
      final scores = List<double>.filled(labels.length, 0);
      scores[1] = 0.4; // Fire alarm
      scores[5] = 0.7; // Smoke detector
      final match = matcher.bestMatch(scores);
      expect(match!.category, SoundCategory.fireAlarm);
      expect(match.confidence, closeTo(0.7, 1e-9));
      expect(match.label, 'Smoke detector, smoke alarm');
    });

    test('returns null when nothing mapped has a positive score', () {
      final matcher = SoundMatcher(labels);
      expect(matcher.bestMatch(List<double>.filled(labels.length, 0)), isNull);
      expect(matcher.bestMatch(const <double>[]), isNull);
    });

    test('ignores unmapped classes', () {
      final matcher = SoundMatcher(labels);
      final scores = List<double>.filled(labels.length, 0);
      scores[0] = 0.99; // Speech is not an alert category
      expect(matcher.bestMatch(scores), isNull);
    });

    test('handles a missing label list without crashing', () {
      final matcher = SoundMatcher(const <String>[]);
      expect(matcher.mappedLabelCount, 0);
      expect(matcher.bestMatch(const <double>[0.5]), isNull);
    });
  });
}
