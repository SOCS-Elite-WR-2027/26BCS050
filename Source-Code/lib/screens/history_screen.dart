import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../widgets/alert_card.dart';

/// History tab: locally stored live detections and test simulations.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all alerts?'),
        content: const Text(
          'This removes every saved live detection and test simulation from '
          'this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final history = controller.history;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert history'),
        actions: [
          IconButton(
            tooltip: 'Clear all history',
            onPressed:
                history.isEmpty ? null : () => _confirmClear(context),
            icon: const Icon(Icons.delete_sweep_rounded),
            iconSize: 28,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 84,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No alerts yet',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Live detections and clearly labelled Test Mode '
                      'simulations will appear here. History is stored only '
                      'on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              itemCount: history.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Text(
                    '${history.length} saved alert${history.length == 1 ? '' : 's'} • Stored only on this device',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  );
                }
                final record = history[index - 1];
                return AlertCard(
                  record: record,
                  onDelete: () => controller.deleteAlert(record.id),
                );
              },
            ),
    );
  }
}
