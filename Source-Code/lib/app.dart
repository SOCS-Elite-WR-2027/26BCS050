import 'package:material_ui/material_ui.dart';

import 'core/app_scope.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget. Theme mode is tracked separately so the MaterialApp is only
/// rebuilt when the theme actually changes.
class SafeAlertApp extends StatefulWidget {
  const SafeAlertApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<SafeAlertApp> createState() => _SafeAlertAppState();
}

class _SafeAlertAppState extends State<SafeAlertApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.appState.settings.themeMode;
    widget.appState.addListener(_syncThemeMode);
  }

  void _syncThemeMode() {
    final next = widget.appState.settings.themeMode;
    if (next != _themeMode) setState(() => _themeMode = next);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_syncThemeMode);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.appState,
      child: MaterialApp(
        title: 'SafeAlert Deaf',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _themeMode,
        home: const RootShell(),
      ),
    );
  }
}

/// Bottom navigation between Home, History and Settings.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppScope.of(context).refreshBackgroundState();
    }
  }

  void _openSettings() => setState(() => _index = 2);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(onOpenSettings: _openSettings),
          HistoryScreen(
            onStartMonitoring: () {
              setState(() => _index = 0);
              app.startMonitoring();
            },
          ),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
