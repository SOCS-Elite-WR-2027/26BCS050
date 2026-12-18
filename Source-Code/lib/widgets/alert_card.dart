import 'package:material_ui/material_ui.dart';

import '../models/alert_record.dart';
import '../utils/formatters.dart';
import 'sound_badge.dart';

/// Card showing one alert: icon, sound name, time, LIVE/TEST badge and
/// confidence (for live detections).
class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.record, this.onDelete});

  final AlertRecord record;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final detail = record.isTest
        ? 'Simulated test alert — not a real detection'
        : '${record.sourceLabel} • Confidence ${formatConfidence(record.confidence)}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SoundAvatar(type: record.sound),
            const SizedBox(width: 14),
            Expanded(
              child: Semantics(
                container: true,
                label:
                    '${record.sound.label}, ${record.isTest ? 'test simulation, not a real detection' : 'live detection, confidence ${formatConfidence(record.confidence)}'}, ${formatDateTime(record.timestamp)}',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record.sound.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SourceBadge(source: record.source),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatDateTime(record.timestamp),
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: TextStyle(
                          fontSize: 13,
                          color: record.isTest
                              ? const Color(0xFF8A5A00)
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete ${record.sound.label} alert',
                iconSize: 26,
              ),
          ],
        ),
      ),
    );
  }
}

/// Compact latest-detection tile used on the Home screen.
class LatestAlertCard extends StatelessWidget {
  const LatestAlertCard({super.key, required this.record});

  final AlertRecord record;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final detail = record.isTest
        ? 'Simulated test alert — not a real detection'
        : 'Confidence ${formatConfidence(record.confidence)} • ${record.sourceLabel}';
    return Semantics(
      liveRegion: true,
      container: true,
      label:
          'Latest detection: ${record.sound.label}, ${record.isTest ? 'test simulation, not a real detection' : 'live detection, confidence ${formatConfidence(record.confidence)}'}, at ${formatDateTime(record.timestamp)}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: record.sound.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: record.sound.color, width: 1.5),
          ),
          child: Row(
            children: [
              SoundAvatar(type: record.sound, radius: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.sound.label,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SourceBadge(source: record.source),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDateTime(record.timestamp),
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared section card with a title row.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 19,
                        ),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 14,
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
