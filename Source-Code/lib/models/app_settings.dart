import 'package:material_ui/material_ui.dart';

/// User preferences, persisted locally as JSON.
@immutable
class AppSettings {
  const AppSettings({
    this.sensitivity = 0.6,
    this.vibrationEnabled = true,
    this.visualAlertsEnabled = true,
    this.backgroundMonitoringEnabled = true,
    this.cooldownSeconds = 20,
    this.themeMode = ThemeMode.system,
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
  });

  static const int minCooldownSeconds = 5;
  static const int maxCooldownSeconds = 120;

  /// 0 = less sensitive, 1 = more sensitive.
  final double sensitivity;
  final bool vibrationEnabled;
  final bool visualAlertsEnabled;
  final bool backgroundMonitoringEnabled;
  final int cooldownSeconds;
  final ThemeMode themeMode;
  final String emergencyContactName;
  final String emergencyContactPhone;

  /// The YAMNet score needed before an alert fires.
  ///
  /// Higher sensitivity lowers the threshold. The range stays between 0.15
  /// and 0.60 so the detector is neither permanently silent nor noisy.
  double get detectionThreshold =>
      (0.60 - 0.45 * sensitivity).clamp(0.15, 0.60);

  String get sensitivityLabel {
    if (sensitivity < 0.34) return 'Low';
    if (sensitivity < 0.67) return 'Balanced';
    return 'High';
  }

  Duration get cooldown => Duration(seconds: cooldownSeconds);

  bool get hasEmergencyContact => emergencyContactPhone.trim().isNotEmpty;

  AppSettings copyWith({
    double? sensitivity,
    bool? vibrationEnabled,
    bool? visualAlertsEnabled,
    bool? backgroundMonitoringEnabled,
    int? cooldownSeconds,
    ThemeMode? themeMode,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) {
    return AppSettings(
      sensitivity: sensitivity ?? this.sensitivity,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      visualAlertsEnabled: visualAlertsEnabled ?? this.visualAlertsEnabled,
      backgroundMonitoringEnabled:
          backgroundMonitoringEnabled ?? this.backgroundMonitoringEnabled,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      themeMode: themeMode ?? this.themeMode,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'sensitivity': sensitivity,
    'vibrationEnabled': vibrationEnabled,
    'visualAlertsEnabled': visualAlertsEnabled,
    'backgroundMonitoringEnabled': backgroundMonitoringEnabled,
    'cooldownSeconds': cooldownSeconds,
    'themeMode': themeMode.name,
    'emergencyContactName': emergencyContactName,
    'emergencyContactPhone': emergencyContactPhone,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const defaults = AppSettings();
    final themeName = json['themeMode'] as String?;
    var theme = defaults.themeMode;
    for (final mode in ThemeMode.values) {
      if (mode.name == themeName) theme = mode;
    }
    final rawSensitivity = (json['sensitivity'] as num?)?.toDouble();
    final rawCooldown = (json['cooldownSeconds'] as num?)?.toInt();
    return AppSettings(
      sensitivity: rawSensitivity?.clamp(0.0, 1.0) ?? defaults.sensitivity,
      vibrationEnabled:
          json['vibrationEnabled'] as bool? ?? defaults.vibrationEnabled,
      visualAlertsEnabled:
          json['visualAlertsEnabled'] as bool? ?? defaults.visualAlertsEnabled,
      backgroundMonitoringEnabled:
          json['backgroundMonitoringEnabled'] as bool? ??
          defaults.backgroundMonitoringEnabled,
      cooldownSeconds:
          (rawCooldown ?? defaults.cooldownSeconds)
              .clamp(minCooldownSeconds, maxCooldownSeconds)
              .toInt(),
      themeMode: theme,
      emergencyContactName:
          json['emergencyContactName'] as String? ??
          defaults.emergencyContactName,
      emergencyContactPhone:
          json['emergencyContactPhone'] as String? ??
          defaults.emergencyContactPhone,
    );
  }
}
