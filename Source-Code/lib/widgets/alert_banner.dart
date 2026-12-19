import 'package:material_ui/material_ui.dart';

import '../core/time_format.dart';
import '../models/sound_detection.dart';

/// Prominent, static visual alert. Deliberately avoids flashing or strobing.
class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    required this.detection,
    required this.isTest,
    required this.onDismiss,
  });

  final SoundDetection? detection;
  final bool isTest;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final current = detection;
    if (current == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final category = current.category;
    final background = Color.alphaBlend(
      category.color.withValues(alpha: dark ? 0.26 : 0.10),
      scheme.surface,
    );
    final time = TimeFormat.clock(current.timestamp);
    final label = isTest
        ? 'Test alert: ${category.name}'
        : '${category.name} detected';

    return Semantics(
      liveRegion: true,
      container: true,
      label:
          '$label at $time. ${current.confidencePercent} percent confidence.'
          '${isTest ? ' This is a test, no sound was detected.' : ''}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: category.color, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: category.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category.icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (isTest)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: category.color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'TEST',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  Text(
                    category.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isTest
                        ? 'Test preview at $time - no sound was detected'
                        : 'Detected at $time',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _Pill(
                        text: '${current.confidencePercent}% confidence',
                        color: category.color,
                      ),
                      _Pill(
                        text: isTest ? 'Not saved' : 'Saved to history',
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Dismiss alert',
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
