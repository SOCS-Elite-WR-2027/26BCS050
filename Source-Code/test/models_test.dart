import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/alert_record.dart';
import 'package:safealert_deaf/models/app_settings.dart';
import 'package:safealert_deaf/models/sound_type.dart';
import 'package:safealert_deaf/utils/formatters.dart';

void main() {
  group('SoundType', () {
    test('maps YAMNet class indices for all supported sounds', () {
      expect(SoundType.fireAlarm.yamnetIndices, containsAll([394, 393, 382]));
      expect(SoundType.siren.yamnetIndices, containsAll([390, 391]));
      expect(SoundType.doorbell.yamnetIndices, containsAll([349, 350]));
      expect(SoundType.babyCry.yamnetIndices, containsAll([20, 19]));
      for (final type in SoundType.values) {
        expect(type.yamnetIndices, isNotEmpty);
        expect(type.label, isNotEmpty);
      }
    });

    test('fromId round-trips and falls back safely', () {
      for (final type in SoundType.values) {
        expect(SoundType.fromId(type.id), type);
      }
      expect(SoundType.fromId('unknown'), SoundType.fireAlarm);
      expect(SoundType.fromId(null), SoundType.fireAlarm);
    });
  });

  group('AlertRecord', () {
    test('JSON round-trip for live and test records', () {
      final live = AlertRecord(
        id: 'abc',
        sound: SoundType.siren,
        timestamp: DateTime(2026, 12, 17, 22, 5, 9),
        confidence: 0.87,
        source: AlertSource.live,
      );
      final restoredLive = AlertRecord.fromJson(live.toJson());
      expect(restoredLive.id, live.id);
      expect(restoredLive.sound, live.sound);
      expect(restoredLive.timestamp, live.timestamp);
      expect(restoredLive.confidence, closeTo(0.87, 1e-9));
      expect(restoredLive.source, AlertSource.live);
      expect(restoredLive.isTest, isFalse);
      expect(restoredLive.sourceLabel, 'Live detection');

      final testRecord = AlertRecord(
        id: 't1',
        sound: SoundType.babyCry,
        timestamp: DateTime(2026, 1, 2, 3, 4, 5),
        confidence: 1,
        source: AlertSource.test,
      );
      final restoredTest = AlertRecord.fromJson(testRecord.toJson());
      expect(restoredTest.isTest, isTrue);
      expect(restoredTest.sourceLabel, 'Test simulation');
    });

    test('fromJson tolerates missing/unknown fields', () {
      final record = AlertRecord.fromJson({
        'id': 'x',
        'soundId': 'nope',
        'timestamp': 'not-a-date',
        'confidence': 'bad',
        'source': 'weird',
      });
      expect(record.sound, SoundType.fireAlarm);
      expect(record.confidence, 0);
      expect(record.source, AlertSource.live);
      expect(record.timestamp.millisecondsSinceEpoch, 0);
    });
  });

  group('AppSettings', () {
    test('defaults are accessible and safe', () {
      const s = AppSettings();
      expect(s.vibrationEnabled, isTrue);
      expect(s.strongVibration, isTrue);
      expect(s.visualAlertsEnabled, isTrue);
      expect(s.pulseSpeed, AlertPulseSpeed.medium);
      expect(s.themeMode, AppThemeMode.system);
      expect(s.sensitivity, DetectionSensitivity.medium);
      expect(s.hasContact, isFalse);
      expect(s.isPhoneValid, isTrue);
      expect(s.effectiveSosMessage, AppSettings.defaultSosMessage);
    });

    test('JSON round-trip preserves custom values', () {
      const s = AppSettings(
        vibrationEnabled: false,
        strongVibration: false,
        visualAlertsEnabled: false,
        pulseSpeed: AlertPulseSpeed.slow,
        highContrast: true,
        themeMode: AppThemeMode.dark,
        sensitivity: DetectionSensitivity.high,
        contactName: 'Amma',
        contactPhone: '+91 98765 43210',
        sosMessage: 'Please help me.',
      );
      final restored = AppSettings.fromJson(s.toJson());
      expect(restored.vibrationEnabled, isFalse);
      expect(restored.strongVibration, isFalse);
      expect(restored.visualAlertsEnabled, isFalse);
      expect(restored.pulseSpeed, AlertPulseSpeed.slow);
      expect(restored.highContrast, isTrue);
      expect(restored.themeMode, AppThemeMode.dark);
      expect(restored.sensitivity, DetectionSensitivity.high);
      expect(restored.contactName, 'Amma');
      expect(restored.contactPhone, '+91 98765 43210');
      expect(restored.sosMessage, 'Please help me.');
      expect(restored.cleanedPhone, '919876543210');
      expect(restored.hasContact, isTrue);
    });

    test('fromJson falls back on invalid enum values', () {
      final restored = AppSettings.fromJson({
        'pulseSpeed': 'warp',
        'themeMode': 'neon',
        'sensitivity': 'extreme',
        'vibrationEnabled': 'yes',
      });
      expect(restored.pulseSpeed, AlertPulseSpeed.medium);
      expect(restored.themeMode, AppThemeMode.system);
      expect(restored.sensitivity, DetectionSensitivity.medium);
      expect(restored.vibrationEnabled, isTrue);
    });

    test('phone validation and SOS message fallback', () {
      expect(
        const AppSettings(contactPhone: '12').hasContact,
        isFalse,
      );
      expect(
        const AppSettings(contactPhone: '12').isPhoneValid,
        isFalse,
      );
      expect(
        const AppSettings(contactPhone: '123').hasContact,
        isTrue,
      );
      expect(
        const AppSettings(contactPhone: '+1 (555) 010-9999').isPhoneValid,
        isTrue,
      );
      expect(
        const AppSettings(contactPhone: '1234567890123456').isPhoneValid,
        isFalse,
      );
      expect(
        const AppSettings(sosMessage: '   ').effectiveSosMessage,
        AppSettings.defaultSosMessage,
      );
      expect(
        const AppSettings(contactPhone: '123').copyWith(contactName: 'A').contactName,
        'A',
      );
    });

    test('visual pulse speed never strobes rapidly', () {
      for (final speed in AlertPulseSpeed.values) {
        final fullCycle = speed.halfCycle * 2;
        expect(
          fullCycle.inMilliseconds,
          greaterThanOrEqualTo(1500),
          reason: '${speed.label} full cycle should stay gentle',
        );
      }
    });
  });

  group('formatters', () {
    test('formatTime handles midnight, noon and PM', () {
      expect(formatTime(DateTime(2026, 1, 1, 0, 5, 9)), '12:05:09 AM');
      expect(formatTime(DateTime(2026, 1, 1, 12, 0, 0)), '12:00:00 PM');
      expect(formatTime(DateTime(2026, 12, 17, 22, 42, 18)), '10:42:18 PM');
    });

    test('formatDate and formatDateTime', () {
      expect(formatDate(DateTime(2026, 12, 17)), '17 Dec 2026');
      expect(
        formatDateTime(DateTime(2026, 12, 17, 22, 42, 18)),
        '17 Dec 2026, 10:42:18 PM',
      );
    });

    test('formatConfidence clamps and rounds', () {
      expect(formatConfidence(0.864), '86%');
      expect(formatConfidence(1.4), '100%');
      expect(formatConfidence(-0.2), '0%');
    });
  });
}
