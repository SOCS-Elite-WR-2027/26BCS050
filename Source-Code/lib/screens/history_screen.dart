import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../core/time_format.dart';
import '../models/alert_event.dart';
import '../widgets/empty_state.dart';

/// Saved detections with timestamps, categories and confidence scores.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.onStartMonitoring});

  final VoidCallback onStartMonitoring;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final history = app.history;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert history'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Clear history',
            onPressed: history.isEmpty ? null : () => _confirmClear(context),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: history.isEmpty
          ? EmptyState(
              icon: Icons.history_rounded,
              title: 'No alerts yet',
              message:
                  'Detected sounds will appear here with their time and confidence. '
                  'Test previews are never saved.',
              action: FilledButton.icon(
                onPressed: onStartMonitoring,
                icon: const Icon(Icons.mic_rounded),
                label: const Text('Start monitoring'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: history.length + 1,
              separatorBuilder: (_, index) =>
                  index == 0 ? const SizedBox.shrink() : const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${history.length} saved on this device - newest first',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return _HistoryTile(event: history[index - 1]);
              },
            ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final app = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear alert history?'),
        content: const Text(
          'This permanently removes every saved detection from this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await app.clearHistory();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Alert history cleared.')));
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.event});

  final AlertEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final category = event.category;
    final color = category?.color ?? scheme.primary;
    final icon = category?.icon ?? Icons.notifications_active_outlined;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.categoryName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  TimeFormat.dateTime(event.timestamp),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${event.confidencePercent}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
