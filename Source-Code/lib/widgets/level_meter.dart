import 'package:material_ui/material_ui.dart';

/// Static live microphone level. No animation or flashing is used.
class LevelMeter extends StatelessWidget {
  const LevelMeter({super.key, required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = level.clamp(0.0, 1.0);
    final percent = (value * 100).round();
    return Semantics(
      label: 'Microphone activity',
      value: '$percent percent',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Microphone activity',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: value > 0.8 ? scheme.error : scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
