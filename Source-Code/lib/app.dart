import 'package:material_ui/material_ui.dart';

import 'screens/alert_overlay.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/test_mode_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

/// Root widget: Material 3 light/dark themes, four-tab navigation shell and
/// the full-screen alert overlay host.
class SafeAlertApp extends StatefulWidget {
  const SafeAlertApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<SafeAlertApp> createState() => _SafeAlertAppState();
}

class _SafeAlertAppState extends State<SafeAlertApp> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final settings = controller.settings;
        final activeAlert = controller.activeAlert;
        return MaterialApp(
          title: 'SafeAlert Deaf',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(highContrast: settings.highContrast),
          darkTheme: AppTheme.dark(highContrast: settings.highContrast),
          themeMode: settings.themeMode.themeMode,
          home: Stack(
            fit: StackFit.expand,
            children: [
              _AppShell(
                controller: controller,
                index: _tabIndex,
                onIndexChanged: (index) => setState(() => _tabIndex = index),
              ),
              if (activeAlert != null)
                AlertOverlay(
                  key: ValueKey<String>(activeAlert.id),
                  record: activeAlert,
                  settings: settings,
                  onDismiss: controller.dismissAlert,
                  onSos: controller.sendSos,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({
    required this.controller,
    required this.index,
    required this.onIndexChanged,
  });

  final AppController controller;
  final int index;
  final ValueChanged<int> onIndexChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          HomeScreen(
            controller: controller,
            onOpenHistory: () => onIndexChanged(1),
            onOpenSettings: () => onIndexChanged(3),
            onOpenTest: () => onIndexChanged(2),
          ),
          HistoryScreen(controller: controller),
          TestModeScreen(controller: controller),
          SettingsScreen(controller: controller),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onIndexChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.hearing_outlined),
            selectedIcon: Icon(Icons.hearing_rounded),
            label: 'Listen',
            tooltip: 'Listen for environmental sounds',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
            tooltip: 'Alert history',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science_rounded),
            label: 'Test',
            tooltip: 'Test mode — simulated alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }
}
