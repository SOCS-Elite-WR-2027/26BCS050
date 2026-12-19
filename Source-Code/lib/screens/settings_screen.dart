import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../core/constants.dart';
import '../models/app_settings.dart';
import '../widgets/section_header.dart';

/// Detection, alert, contact, appearance and about settings.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _contactInitialized = false;
  String? _contactError;
  bool? _ignoringBatteryOptimizations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_contactInitialized) return;
    final settings = AppScope.of(context).settings;
    _nameController.text = settings.emergencyContactName;
    _phoneController.text = settings.emergencyContactPhone;
    _contactInitialized = true;
    unawaited(_loadBatteryState());
  }

  Future<void> _loadBatteryState() async {
    final app = AppScope.of(context);
    final ignoring = await app.canIgnoreBatteryOptimizations();
    if (!mounted) return;
    setState(() => _ignoringBatteryOptimizations = ignoring);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final settings = app.settings;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            const SectionHeader('Detection'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ValueRow(
                      label: 'Sensitivity',
                      value:
                          '${settings.sensitivityLabel} · threshold ${settings.detectionThreshold.toStringAsFixed(2)}',
                    ),
                    Slider(
                      value: settings.sensitivity,
                      min: 0,
                      max: 1,
                      divisions: 20,
                      label: '${(settings.sensitivity * 100).round()}%',
                      semanticFormatterCallback: (value) =>
                          '${(value * 100).round()} percent',
                      onChanged: (value) => app.updateSettings(
                        app.settings.copyWith(sensitivity: value),
                      ),
                    ),
                    Text(
                      'Higher sensitivity detects quieter sounds but can also '
                      'raise false alerts. Lower it if you get alerts from '
                      'everyday noise.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Divider(height: 28),
                    _ValueRow(
                      label: 'Alert cooldown',
                      value: '${settings.cooldownSeconds} s',
                    ),
                    Slider(
                      value: settings.cooldownSeconds.toDouble(),
                      min: AppSettings.minCooldownSeconds.toDouble(),
                      max: AppSettings.maxCooldownSeconds.toDouble(),
                      divisions:
                          (AppSettings.maxCooldownSeconds -
                              AppSettings.minCooldownSeconds) ~/
                          5,
                      label: '${settings.cooldownSeconds} s',
                      semanticFormatterCallback: (value) =>
                          '${value.round()} seconds',
                      onChanged: (value) => app.updateSettings(
                        app.settings.copyWith(
                          cooldownSeconds: value.round(),
                        ),
                      ),
                    ),
                    Text(
                      'After an alert for a sound, that same sound is ignored '
                      'for this long so one alarm does not alert repeatedly.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('Alerts'),
            Card(
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration_rounded),
                    title: const Text('Vibration alerts'),
                    subtitle: const Text(
                      'Strong vibration with a different pattern per sound',
                    ),
                    value: settings.vibrationEnabled,
                    onChanged: (value) => app.updateSettings(
                      app.settings.copyWith(vibrationEnabled: value),
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.visibility_outlined),
                    title: const Text('Visual alerts'),
                    subtitle: const Text(
                      'Show a large, high-contrast alert banner',
                    ),
                    value: settings.visualAlertsEnabled,
                    onChanged: (value) => app.updateSettings(
                      app.settings.copyWith(visualAlertsEnabled: value),
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Background monitoring'),
                    subtitle: const Text(
                      'Keep listening while minimised or locked, using an '
                      'Android foreground service',
                    ),
                    value: settings.backgroundMonitoringEnabled,
                    onChanged: (value) => app.updateSettings(
                      app.settings.copyWith(
                        backgroundMonitoringEnabled: value,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SectionHeader('Emergency contact'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'The SOS button on the home screen opens a pre-filled '
                      'text message to this person.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Contact name',
                        hintText: 'e.g. Alex',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone number',
                        hintText: 'e.g. +1 555 010 1234',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        errorText: _contactError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: _saveContact,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save emergency contact'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('Appearance'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Theme',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                        ],
                        selected: <ThemeMode>{settings.themeMode},
                        onSelectionChanged: (selection) => app.updateSettings(
                          app.settings.copyWith(themeMode: selection.first),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (theme.platform == TargetPlatform.android) ...<Widget>[
              const SectionHeader('Monitoring reliability'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.battery_saver_outlined),
                  title: const Text('Battery optimisation'),
                  subtitle: Text(
                    _ignoringBatteryOptimizations == true
                        ? 'Already allowed to run in the background.'
                        : 'Allow SafeAlert to keep monitoring when the screen is locked. Some phones stop background apps otherwise.',
                  ),
                  trailing: _ignoringBatteryOptimizations == true
                      ? const Icon(Icons.check_circle_outline_rounded)
                      : TextButton(
                          onPressed: () => app
                              .requestIgnoreBatteryOptimizations()
                              .then((_) => _loadBatteryState()),
                          child: const Text('Open'),
                        ),
                ),
              ),
            ],
            const SectionHeader('About'),
            Card(
              child: Column(
                children: <Widget>[
                  const ListTile(
                    leading: Icon(Icons.info_outline_rounded),
                    title: Text('Version'),
                    trailing: Text(AppConstants.version),
                  ),
                  const Divider(),
                  const ListTile(
                    leading: Icon(Icons.graphic_eq_rounded),
                    title: Text('Sound recognition'),
                    subtitle: Text(
                      'YAMNet (AudioSet), running fully on-device with LiteRT/TFLite.',
                    ),
                  ),
                  const Divider(),
                  const ListTile(
                    leading: Icon(Icons.lock_outline_rounded),
                    title: Text('Privacy'),
                    subtitle: Text(
                      'Microphone audio is processed in memory only. No recordings are saved and nothing is sent to a server.',
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.shield_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppConstants.disclaimer,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveContact() async {
    final phone = _phoneController.text.trim();
    if (phone.isNotEmpty &&
        !RegExp(r'^[+]?[0-9 ()\-]{3,20}$').hasMatch(phone)) {
      setState(() => _contactError = 'Enter a valid phone number.');
      return;
    }
    setState(() => _contactError = null);
    final app = AppScope.of(context);
    await app.saveEmergencyContact(
      name: _nameController.text,
      phone: phone,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          phone.isEmpty
              ? 'Emergency contact removed.'
              : 'Emergency contact saved.',
        ),
      ),
    );
  }
}

/// Slider bounds kept next to the settings model.
class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
