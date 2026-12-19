import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safealert_deaf/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults are usable and threshold is in range', () {
      const settings = AppSettings();
      expect(settings.detectionThreshold, inInclusiveRange(0.15, 0.60));
      expect(settings.cooldownSeconds, inInclusiveRange(5, 120));
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.hasEmergencyContact, isFalse);
    });

    test('higher sensitivity lowers the detection threshold', () {
      const low = AppSettings(sensitivity: 0.1);
      const high = AppSettings(sensitivity: 0.9);
      expect(high.detectionThreshold, lessThan(low.detectionThreshold));
    });

    test('JSON round-trip preserves every field', () {
      const original = AppSettings(
        sensitivity: 0.35,
        vibrationEnabled: false,
        visualAlertsEnabled: true,
        backgroundMonitoringEnabled: false,
        cooldownSeconds: 45,
        themeMode: ThemeMode.dark,
        emergencyContactName: 'Alex',
        emergencyContactPhone: '+15550101234',
      );
      final restored = AppSettings.fromJson(original.toJson());
      expect(restored.sensitivity, closeTo(0.35, 1e-9));
      expect(restored.vibrationEnabled, isFalse);
      expect(restored.visualAlertsEnabled, isTrue);
      expect(restored.backgroundMonitoringEnabled, isFalse);
      expect(restored.cooldownSeconds, 45);
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.emergencyContactName, 'Alex');
      expect(restored.emergencyContactPhone, '+15550101234');
      expect(restored.hasEmergencyContact, isTrue);
    });

    test('partial or invalid JSON falls back safely', () {
      final restored = AppSettings.fromJson(<String, dynamic>{
        'sensitivity': 5,
        'cooldownSeconds': 1000,
        'themeMode': 'not-a-theme',
      });
      expect(restored.sensitivity, 1.0);
      expect(restored.cooldownSeconds, 120);
      expect(restored.themeMode, ThemeMode.system);
    });

    test('copyWith changes only the requested field', () {
      const original = AppSettings();
      final changed = original.copyWith(cooldownSeconds: 60);
      expect(changed.cooldownSeconds, 60);
      expect(changed.sensitivity, original.sensitivity);
      expect(changed.themeMode, original.themeMode);
    });
  });
}
