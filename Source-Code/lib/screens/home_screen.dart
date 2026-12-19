import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../models/sound_category.dart';
import '../state/app_state.dart';
import '../widgets/alert_banner.dart';
import '../widgets/disclaimer_card.dart';
import '../widgets/monitoring_card.dart';
import '../widgets/section_header.dart';
import '../widgets/sos_button.dart';
import '../widgets/sound_category_grid.dart';
import '../widgets/test_mode_card.dart';

/// Dashboard: monitoring control, latest alert, SOS and test mode.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('SafeAlert Deaf'),
            Text(
              'Sound awareness',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            AlertBanner(
              detection: app.lastDetection,
              isTest: app.lastDetectionWasTest,
              onDismiss: app.dismissAlert,
            ),
            if (app.lastDetection != null) const SizedBox(height: 12),
            MonitoringCard(
              status: app.status,
              statusMessage: app.statusMessage,
              level: app.level,
              backgroundServiceRunning: app.backgroundServiceRunning,
              backgroundMonitoringEnabled:
                  app.settings.backgroundMonitoringEnabled,
              onStartStop: () {
                if (app.isMonitoring) {
                  app.stopMonitoring();
                } else {
                  app.startMonitoring();
                }
              },
            ),
            const SizedBox(height: 12),
            SosButton(
              contactName: app.settings.emergencyContactName,
              contactPhone: app.settings.emergencyContactPhone,
              onPressed: () => _sendSos(context, app),
            ),
            const SizedBox(height: 20),
            const SectionHeader('Sounds we watch for'),
            const SoundCategoryGrid(categories: SoundCategory.all),
            const SizedBox(height: 20),
            TestModeCard(onTest: app.previewTestAlert),
            const SizedBox(height: 20),
            const DisclaimerCard(),
          ],
        ),
      ),
    );
  }

  Future<void> _sendSos(BuildContext context, AppState app) async {
    final outcome = await app.sendSos();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (outcome) {
      case SosOutcome.opened:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Opening your messaging app with an SOS message.'),
          ),
        );
      case SosOutcome.noContact:
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Add an emergency contact first.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: onOpenSettings,
            ),
          ),
        );
      case SosOutcome.failed:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Could not open the messaging app on this device.'),
          ),
        );
    }
  }
}
