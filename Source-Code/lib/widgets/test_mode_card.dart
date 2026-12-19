import 'package:material_ui/material_ui.dart';

import '../models/sound_category.dart';

/// Clearly-labelled preview of alerts. Never presented as real recognition.
class TestModeCard extends StatelessWidget {
  const TestModeCard({super.key, required this.onTest});

  final ValueChanged<SoundCategory> onTest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.science_outlined, color: scheme.tertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Test alert mode',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'TEST ONLY',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onTertiary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Preview the visual alert and vibration pattern for each sound. '
            'These are not real detections and are never saved to history.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final category in SoundCategory.all)
                ActionChip(
                  avatar: Icon(category.icon, color: category.color, size: 20),
                  label: Text('Test ${category.name}'),
                  onPressed: () => onTest(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
