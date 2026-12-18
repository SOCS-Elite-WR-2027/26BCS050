import 'package:material_ui/material_ui.dart';

/// The environmental sounds SafeAlert Deaf can recognise.
///
/// [yamnetIndices] are AudioSet class indices from the YAMNet model class map
/// (https://github.com/tensorflow/models/blob/master/research/audioset/yamnet/yamnet_class_map.csv).
enum SoundType {
  fireAlarm(
    id: 'fire_alarm',
    label: 'Fire alarm',
    description: 'Smoke or fire alarm sounding',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFB3261E),
    yamnetIndices: [394, 393, 382],
  ),
  siren(
    id: 'siren',
    label: 'Siren',
    description: 'Emergency vehicle or civil defence siren',
    icon: Icons.campaign_rounded,
    color: Color(0xFF9A4A00),
    yamnetIndices: [390, 391, 317, 318, 319],
  ),
  doorbell(
    id: 'doorbell',
    label: 'Doorbell',
    description: 'Doorbell or ding-dong chime',
    icon: Icons.doorbell_rounded,
    color: Color(0xFF0B5CAD),
    yamnetIndices: [349, 350],
  ),
  babyCry(
    id: 'baby_cry',
    label: 'Baby cry',
    description: 'Infant crying',
    icon: Icons.child_care_rounded,
    color: Color(0xFF7A2E8E),
    yamnetIndices: [20, 19],
  );

  const SoundType({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.yamnetIndices,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;

  /// High-contrast accent colour (white text is readable on it in both themes).
  final Color color;
  final List<int> yamnetIndices;

  static SoundType fromId(String? id) {
    for (final type in SoundType.values) {
      if (type.id == id) return type;
    }
    return SoundType.fireAlarm;
  }
}
