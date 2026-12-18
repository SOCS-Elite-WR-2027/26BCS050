import 'package:material_ui/material_ui.dart';

/// Visual pulse speed. Every option is deliberately gentle: the fastest full
/// cycle is still 1.5 seconds, so the alert never strobes rapidly.
enum AlertPulseSpeed {
  slow(Duration(milliseconds: 1400), 'Slow'),
  medium(Duration(milliseconds: 1000), 'Medium'),
  fast(Duration(milliseconds: 750), 'Fast');

  const AlertPulseSpeed(this.halfCycle, this.label);

  /// Duration of one fade in / fade out half-cycle.
  final Duration halfCycle;
  final String label;

  /// Minimum opacity of the alert content during the gentle pulse.
  static const double minOpacity = 0.78;
  static const double minScale = 0.96;
}

/// How readily the classifier accepts a sound.
enum DetectionSensitivity {
  low(0.50, 3, 'Low'),
  medium(0.35, 2, 'Medium'),
  high(0.24, 2, 'High');

  const DetectionSensitivity(
    this.threshold,
    this.requiredConsecutive,
    this.label,
  );

  final double threshold;
  final int requiredConsecutive;
  final String label;
}

enum AppThemeMode {
  system('System', ThemeMode.system),
  light('Light', ThemeMode.light),
  dark('Dark', ThemeMode.dark);

  const AppThemeMode(this.label, this.themeMode);

  final String label;
  final ThemeMode themeMode;
}

/// All user preferences. Serialised as JSON in SharedPreferences.
class AppSettings {
  const AppSettings({
    this.vibrationEnabled = true,
    this.strongVibration = true,
    this.visualAlertsEnabled = true,
    this.pulseSpeed = AlertPulseSpeed.medium,
    this.highContrast = false,
    this.themeMode = AppThemeMode.system,
    this.sensitivity = DetectionSensitivity.medium,
    this.contactName = '',
    this.contactPhone = '',
    this.sosMessage = defaultSosMessage,
  });

  static const String defaultSosMessage =
      'SOS! I need help. This is an emergency alert from SafeAlert Deaf. '
      'Please contact me or come to my location as soon as possible.';

  final bool vibrationEnabled;
  final bool strongVibration;
  final bool visualAlertsEnabled;
  final AlertPulseSpeed pulseSpeed;
  final bool highContrast;
  final AppThemeMode themeMode;
  final DetectionSensitivity sensitivity;
  final String contactName;
  final String contactPhone;
  final String sosMessage;

  /// Digits only, used for validation and the sms: URI.
  String get cleanedPhone => contactPhone.replaceAll(RegExp(r'[^0-9]'), '');

  bool get hasContact => cleanedPhone.length >= 3;

  String get effectiveSosMessage {
    final trimmed = sosMessage.trim();
    return trimmed.isEmpty ? defaultSosMessage : trimmed;
  }

  /// Phone number is either empty (allowed) or has a plausible digit count.
  bool get isPhoneValid {
    if (contactPhone.trim().isEmpty) return true;
    final digits = cleanedPhone.length;
    return digits >= 3 && digits <= 15;
  }

  AppSettings copyWith({
    bool? vibrationEnabled,
    bool? strongVibration,
    bool? visualAlertsEnabled,
    AlertPulseSpeed? pulseSpeed,
    bool? highContrast,
    AppThemeMode? themeMode,
    DetectionSensitivity? sensitivity,
    String? contactName,
    String? contactPhone,
    String? sosMessage,
  }) {
    return AppSettings(
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      strongVibration: strongVibration ?? this.strongVibration,
      visualAlertsEnabled: visualAlertsEnabled ?? this.visualAlertsEnabled,
      pulseSpeed: pulseSpeed ?? this.pulseSpeed,
      highContrast: highContrast ?? this.highContrast,
      themeMode: themeMode ?? this.themeMode,
      sensitivity: sensitivity ?? this.sensitivity,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      sosMessage: sosMessage ?? this.sosMessage,
    );
  }

  Map<String, dynamic> toJson() => {
        'vibrationEnabled': vibrationEnabled,
        'strongVibration': strongVibration,
        'visualAlertsEnabled': visualAlertsEnabled,
        'pulseSpeed': pulseSpeed.name,
        'highContrast': highContrast,
        'themeMode': themeMode.name,
        'sensitivity': sensitivity.name,
        'contactName': contactName,
        'contactPhone': contactPhone,
        'sosMessage': sosMessage,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    T enumValue<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final value in values) {
        if (value.name == name) return value;
      }
      return fallback;
    }

    bool boolValue(Object? value, bool fallback) =>
        value is bool ? value : fallback;

    String stringValue(Object? value, String fallback) =>
        value is String ? value : fallback;

    return AppSettings(
      vibrationEnabled: boolValue(json['vibrationEnabled'], true),
      strongVibration: boolValue(json['strongVibration'], true),
      visualAlertsEnabled: boolValue(json['visualAlertsEnabled'], true),
      pulseSpeed: enumValue(
        AlertPulseSpeed.values,
        json['pulseSpeed'],
        AlertPulseSpeed.medium,
      ),
      highContrast: boolValue(json['highContrast'], false),
      themeMode: enumValue(
        AppThemeMode.values,
        json['themeMode'],
        AppThemeMode.system,
      ),
      sensitivity: enumValue(
        DetectionSensitivity.values,
        json['sensitivity'],
        DetectionSensitivity.medium,
      ),
      contactName: stringValue(json['contactName'], ''),
      contactPhone: stringValue(json['contactPhone'], ''),
      sosMessage: stringValue(json['sosMessage'], defaultSosMessage),
    );
  }
}
