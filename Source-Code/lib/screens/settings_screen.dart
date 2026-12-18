import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../state/app_controller.dart';
import '../widgets/alert_card.dart';
import '../widgets/disclaimer_banner.dart';

/// Settings tab: vibration, visual alerts, theme, detection sensitivity and
/// emergency contact details. Everything is stored locally.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _nameController = TextEditingController(text: settings.contactName);
    _phoneController = TextEditingController(text: settings.contactPhone);
    _messageController = TextEditingController(text: settings.sosMessage);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _update(AppSettings Function(AppSettings current) change) {
    widget.controller.updateSettings(change(widget.controller.settings));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = widget.controller.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          SectionCard(
            title: 'Vibration & visual alerts',
            icon: Icons.vibration_rounded,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Vibration alerts',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Vibrate when a supported sound is detected or simulated',
                ),
                value: s.vibrationEnabled,
                onChanged: (value) =>
                    _update((current) => current.copyWith(vibrationEnabled: value)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Strong vibration',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  s.vibrationEnabled
                      ? 'Longer, stronger repeating pattern'
                      : 'Turn on vibration alerts first',
                ),
                value: s.strongVibration,
                onChanged: s.vibrationEnabled
                    ? (value) => _update(
                          (current) => current.copyWith(strongVibration: value),
                        )
                    : null,
              ),
              const Divider(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Full-screen visual alerts',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Show a high-contrast alert screen with sound name and time',
                ),
                value: s.visualAlertsEnabled,
                onChanged: (value) => _update(
                  (current) => current.copyWith(visualAlertsEnabled: value),
                ),
              ),
              const SizedBox(height: 12),
              _LabeledControl(
                label: 'Visual pulse speed',
                description:
                    'Gentle fade only — never rapid flashing. Even the fastest '
                    'option completes a full cycle in 1.5 seconds.',
                child: SegmentedButton<AlertPulseSpeed>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size(0, 52)),
                  ),
                  segments: [
                    for (final speed in AlertPulseSpeed.values)
                      ButtonSegment<AlertPulseSpeed>(
                        value: speed,
                        label: Text(speed.label),
                      ),
                  ],
                  selected: {s.pulseSpeed},
                  onSelectionChanged: (selection) => _update(
                    (current) => current.copyWith(pulseSpeed: selection.first),
                  ),
                ),
              ),
              const Divider(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'High contrast colors',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Stronger contrast for text, borders and controls',
                ),
                value: s.highContrast,
                onChanged: (value) => _update(
                  (current) => current.copyWith(highContrast: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Sound detection',
            icon: Icons.tune_rounded,
            children: [
              _LabeledControl(
                label: 'Detection sensitivity',
                description:
                    'Low needs louder, longer sounds. High catches quieter '
                    'sounds but may produce more false alerts. Detection uses '
                    'the offline on-device model.',
                child: SegmentedButton<DetectionSensitivity>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size(0, 52)),
                  ),
                  segments: [
                    for (final level in DetectionSensitivity.values)
                      ButtonSegment<DetectionSensitivity>(
                        value: level,
                        label: Text(level.label),
                      ),
                  ],
                  selected: {s.sensitivity},
                  onSelectionChanged: (selection) => _update(
                    (current) =>
                        current.copyWith(sensitivity: selection.first),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Appearance',
            icon: Icons.palette_outlined,
            children: [
              _LabeledControl(
                label: 'Theme',
                description: 'Light, dark, or follow your device setting.',
                child: SegmentedButton<AppThemeMode>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size(0, 52)),
                  ),
                  segments: [
                    for (final mode in AppThemeMode.values)
                      ButtonSegment<AppThemeMode>(
                        value: mode,
                        label: Text(mode.label),
                      ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (selection) => _update(
                    (current) => current.copyWith(themeMode: selection.first),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Emergency contact & SOS',
            icon: Icons.contact_emergency_rounded,
            subtitle:
                'SOS opens your default SMS app with a pre-filled message. '
                'Nothing is sent automatically and no SMS permission is needed.',
            children: [
              TextField(
                key: const Key('contactNameField'),
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Contact name (optional)',
                  hintText: 'e.g. Amma, Alex, Neighbour',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                onChanged: (value) => _update(
                  (current) => current.copyWith(contactName: value),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('contactPhoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Emergency contact phone number',
                  hintText: '+91 98765 43210',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  helperText:
                      'Include your country code. Digits, spaces, + and - are allowed.',
                  errorText: s.contactPhone.trim().isNotEmpty &&
                          !s.isPhoneValid
                      ? 'Enter a valid phone number (3–15 digits).'
                      : null,
                ),
                onChanged: (value) => _update(
                  (current) => current.copyWith(contactPhone: value),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('sosMessageField'),
                controller: _messageController,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'SOS message',
                  alignLabelWithHint: true,
                  helperText:
                      'Pre-filled in your SMS app when you tap SOS. Leave blank to use the default.',
                ),
                onChanged: (value) => _update(
                  (current) => current.copyWith(sosMessage: value),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    _messageController.text = AppSettings.defaultSosMessage;
                    _update(
                      (current) => current.copyWith(
                        sosMessage: AppSettings.defaultSosMessage,
                      ),
                    );
                  },
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Reset message to default'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'About & safety',
            icon: Icons.info_outline_rounded,
            children: [
              const DisclaimerBanner(),
              const SizedBox(height: 12),
              Text(
                'Sound detection runs on-device with a bundled offline model '
                '(YAMNet, TensorFlow Lite) and listens for fire alarms, '
                'sirens, doorbells and baby cries. Microphone audio is '
                'processed in memory only and is never recorded, saved or '
                'uploaded. No login, no ads and no paid APIs are used.',
                style: TextStyle(
                  fontSize: 14,
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Test Mode simulates alerts for demonstration and is always '
                'labelled TEST. Simulated alerts are never presented as real '
                'sound detections.',
                style: TextStyle(
                  fontSize: 14,
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'SafeAlert Deaf • Version 1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabeledControl extends StatelessWidget {
  const _LabeledControl({
    required this.label,
    required this.description,
    required this.child,
  });

  final String label;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(
            fontSize: 13,
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: child),
      ],
    );
  }
}
