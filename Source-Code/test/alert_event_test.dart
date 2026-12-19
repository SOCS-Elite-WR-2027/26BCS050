import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/alert_event.dart';
import 'package:safealert_deaf/models/sound_category.dart';
import 'package:safealert_deaf/models/sound_detection.dart';

void main() {
  group('AlertEvent', () {
    final timestamp = DateTime(2026, 12, 19, 14, 7, 32);

    test('is built from a detection', () {
      final event = AlertEvent.fromDetection(
        SoundDetection(
          category: SoundCategory.siren,
          confidence: 0.876,
          timestamp: timestamp,
        ),
      );
      expect(event.categoryId, 'siren');
      expect(event.categoryName, 'Siren');
      expect(event.category, SoundCategory.siren);
      expect(event.timestamp, timestamp);
      expect(event.confidencePercent, 88);
      expect(event.id, timestamp.microsecondsSinceEpoch.toString());
    });

    test('JSON round-trip preserves the record', () {
      final original = AlertEvent(
        id: '42',
        categoryId: 'baby_cry',
        categoryName: 'Baby cry',
        timestamp: timestamp,
        confidence: 0.5,
      );
      final restored = AlertEvent.fromJson(original.toJson());
      expect(restored.id, '42');
      expect(restored.categoryId, 'baby_cry');
      expect(restored.categoryName, 'Baby cry');
      expect(restored.timestamp, timestamp);
      expect(restored.confidence, 0.5);
    });

    test('missing fields fall back instead of throwing', () {
      final restored = AlertEvent.fromJson(const <String, dynamic>{});
      expect(restored.categoryName, 'Unknown sound');
      expect(restored.confidence, 0);
      expect(restored.timestamp.millisecondsSinceEpoch, 0);
    });

    test('unknown categories are tolerated', () {
      final restored = AlertEvent.fromJson(const <String, dynamic>{
        'categoryId': 'removed_sound',
        'categoryName': 'Old sound',
      });
      expect(restored.category, isNull);
      expect(restored.categoryName, 'Old sound');
    });
  });
}
