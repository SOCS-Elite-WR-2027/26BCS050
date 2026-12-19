import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/alert_event.dart';
import '../models/app_settings.dart';

/// Offline persistence for settings and alert history.
class StorageService {
  StorageService(this._preferences);

  static const String settingsKey = 'safealert.settings.v1';
  static const String historyKey = 'safealert.history.v1';

  final SharedPreferences _preferences;

  static Future<StorageService> create() async {
    return StorageService(await SharedPreferences.getInstance());
  }

  AppSettings loadSettings() {
    final raw = _preferences.getString(settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return AppSettings.fromJson(decoded);
      if (decoded is Map) {
        return AppSettings.fromJson(decoded.cast<String, dynamic>());
      }
    } on FormatException {
      // Corrupt data falls back to defaults rather than crashing startup.
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) {
    return _preferences.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  List<AlertEvent> loadHistory() {
    final raw = _preferences.getString(historyKey);
    if (raw == null || raw.isEmpty) return <AlertEvent>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <AlertEvent>[];
      return decoded
          .whereType<Map>()
          .map((entry) => AlertEvent.fromJson(entry.cast<String, dynamic>()))
          .where((event) => event.categoryId.isNotEmpty)
          .take(AppConstants.maxHistoryEntries)
          .toList();
    } on FormatException {
      return <AlertEvent>[];
    }
  }

  Future<void> saveHistory(List<AlertEvent> events) {
    final trimmed = events.take(AppConstants.maxHistoryEntries).toList();
    return _preferences.setString(
      historyKey,
      jsonEncode(trimmed.map((event) => event.toJson()).toList()),
    );
  }
}
