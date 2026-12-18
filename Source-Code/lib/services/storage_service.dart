import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_record.dart';
import '../models/app_settings.dart';

/// Offline persistence using SharedPreferences. No network calls are made.
class StorageService {
  static const String settingsKey = 'safealert_settings_v1';
  static const String historyKey = 'safealert_history_v1';

  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(settingsKey);
      if (raw == null || raw.isEmpty) return const AppSettings();
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
    } catch (_) {
      // Persistence failures should never crash the app; settings still apply
      // for the current session.
    }
  }

  Future<List<AlertRecord>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(historyKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final records = <AlertRecord>[];
      for (final item in decoded) {
        if (item is Map) {
          try {
            final record =
                AlertRecord.fromJson(Map<String, dynamic>.from(item));
            if (record.id.isNotEmpty) records.add(record);
          } catch (_) {
            // Skip a corrupt entry rather than losing the whole history.
          }
        }
      }
      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<AlertRecord> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(history.map((e) => e.toJson()).toList());
      await prefs.setString(historyKey, encoded);
    } catch (_) {
      // Ignore write failures; history remains available for this session.
    }
  }
}
