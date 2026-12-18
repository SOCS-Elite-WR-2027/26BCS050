import 'package:material_ui/material_ui.dart';

import '../models/alert_record.dart';
import '../models/sound_type.dart';

/// High-contrast LIVE / TEST badge. Fixed dark backgrounds keep white text
/// readable in both light and dark themes.
class SourceBadge extends StatelessWidget {
  const SourceBadge({super.key, required this.source, this.large = false});

  final AlertSource source;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final isTest = source == AlertSource.test;
    final background = isTest ? const Color(0xFF6B4A00) : const Color(0xFF0B5D1E);
    final label = isTest
        ? (large ? 'TEST ALERT — SIMULATED' : 'TEST')
        : (large ? 'LIVE DETECTION' : 'LIVE');
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 9,
        vertical: large ? 8 : 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(large ? 12 : 8),
        border: Border.all(color: Colors.white70, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: large ? 15 : 11,
          fontWeight: FontWeight.w900,
          letterSpacing: large ? 1.0 : 0.7,
        ),
      ),
    );
  }
}

/// Circular icon for a sound type.
class SoundAvatar extends StatelessWidget {
  const SoundAvatar({super.key, required this.type, this.radius = 28});

  final SoundType type;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: type.color,
        child: Icon(type.icon, color: Colors.white, size: radius * 1.15),
      ),
    );
  }
}
