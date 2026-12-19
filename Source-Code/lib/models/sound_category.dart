import 'package:material_ui/material_ui.dart';

/// The four urgent environmental sounds SafeAlert Deaf recognises.
///
/// Each category maps to one or more AudioSet display names produced by the
/// bundled YAMNet model, has its own icon, alert colour and vibration pattern.
@immutable
class SoundCategory {
  const SoundCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.vibrationPattern,
    required this.audioSetLabels,
  });

  /// Stable identifier used in persistence and cooldown tracking.
  final String id;

  /// Human readable name shown in alerts.
  final String name;

  /// One-line explanation shown on the home screen.
  final String description;

  final IconData icon;
  final Color color;

  /// Android vibration pattern: [delay, vibrate, sleep, vibrate, ...] in ms.
  final List<int> vibrationPattern;

  /// YAMNet / AudioSet class names that map to this category.
  final List<String> audioSetLabels;

  static const fireAlarm = SoundCategory(
    id: 'fire_alarm',
    name: 'Fire alarm',
    description: 'Smoke alarms and fire alerts',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFC62828),
    vibrationPattern: <int>[0, 700, 180, 700, 180, 700, 180, 700],
    audioSetLabels: <String>['Fire alarm', 'Smoke detector, smoke alarm'],
  );

  static const siren = SoundCategory(
    id: 'siren',
    name: 'Siren',
    description: 'Police, ambulance and emergency sirens',
    icon: Icons.emergency_share_rounded,
    color: Color(0xFFE65100),
    vibrationPattern: <int>[0, 900, 250, 900, 250, 900],
    audioSetLabels: <String>[
      'Siren',
      'Civil defense siren',
      'Police car (siren)',
      'Ambulance (siren)',
      'Fire engine, fire truck (siren)',
    ],
  );

  static const doorbell = SoundCategory(
    id: 'doorbell',
    name: 'Doorbell',
    description: 'Doorbells and chimes',
    icon: Icons.doorbell_rounded,
    color: Color(0xFF1565C0),
    vibrationPattern: <int>[0, 250, 120, 250, 400, 250],
    audioSetLabels: <String>['Doorbell', 'Ding-dong', 'Bell'],
  );

  static const babyCry = SoundCategory(
    id: 'baby_cry',
    name: 'Baby cry',
    description: 'A baby or infant crying',
    icon: Icons.child_care_rounded,
    color: Color(0xFFAD1457),
    vibrationPattern: <int>[0, 350, 150, 350, 150, 350, 150, 350],
    audioSetLabels: <String>['Baby cry, infant cry'],
  );

  static const all = <SoundCategory>[fireAlarm, siren, doorbell, babyCry];

  static SoundCategory? byId(String id) {
    for (final category in all) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is SoundCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
