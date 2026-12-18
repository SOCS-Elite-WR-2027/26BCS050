import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/alert_record.dart';
import 'package:safealert_deaf/models/app_settings.dart';
import 'package:safealert_deaf/models/sound_type.dart';
import 'package:safealert_deaf/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads defaults when storage is empty', () async {
    final storage = StorageService();
    final settings = await storage.loadSettings();
    final history = await storage.loadHistory();
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.vibrationEnabled, isTrue);
    expect(history, isEmpty);
  });

  test('saves and restores settings', () async {
    final storage = StorageService();
    const custom = AppSettings(
      themeMode: AppThemeMode.dark,
      highContrast: true,
      pulseSpeed: AlertPulseSpeed.fast,
      sensitivity: DetectionSensitivity.low,
      contactName: 'Amara',
      contactPhone: '+91 98765 43210',
      sosMessage: 'Please help me.',
      vibrationEnabled: false,
    );
    await storage.saveSettings(custom);

    final loaded = await storage.loadSettings();
    expect(loaded.themeMode, AppThemeMode.dark);
    expect(loaded.highContrast, isTrue);
    expect(loaded.pulseSpeed, AlertPulseSpeed.fast);
    expect(loaded.sensitivity, DetectionSensitivity.low);
    expect(loaded.contactName, 'Amara');
    expect(loaded.contactPhone, '+91 98765 43210');
    expect(loaded.sosMessage, 'Please help me.');
    expect(loaded.vibrationEnabled, isFalse);
  });

  test('saves history newest first and skips corrupt entries', () async {
    final storage = StorageService();
    final older = AlertRecord(
      id: 'a',
      sound: SoundType.doorbell,
      timestamp: DateTime(2026, 12, 17, 9, 0, 0),
      confidence: 0.8,
      source: AlertSource.live,
    );
    final newer = AlertRecord(
      id: 'b',
      sound: SoundType.siren,
      timestamp: DateTime(2026, 12, 17, 10, 0, 0),
      confidence: 1.0,
      source: AlertSource.test,
    );
    await storage.saveHistory([older, newer]);

    final loaded = await storage.loadHistory();
    expect(loaded.map((e) => e.id).toList(), ['b', 'a']);
    expect(loaded.first.source, AlertSource.test);
    expect(loaded.last.sound, SoundType.doorbell);
  });

  test('corrupt settings or history fall back safely', () async {
    SharedPreferences.setMockInitialValues({
      StorageService.settingsKey: 'not-json',
      StorageService.historyKey: '{"not":"a list"}',
    });
    final storage = StorageService();
    final settings = await storage.loadSettings();
    final history = await storage.loadHistory();
    expect(settings.themeMode, AppThemeMode.system);
    expect(history, isEmpty);
  });
}
