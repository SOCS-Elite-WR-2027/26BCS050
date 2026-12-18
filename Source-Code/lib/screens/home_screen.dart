import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../widgets/alert_card.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/sos_button.dart';

/// Listen tab: monitoring controls, microphone level, latest detection and the
/// one-gesture SOS button.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenHistory,
    required this.onOpenSettings,
    required this.onOpenTest,
  });

  final AppController controller;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenTest;

  Future<void> _handleSos(BuildContext context) async {
    if (!controller.settings.hasContact) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add an emergency contact in Settings to use SOS.',
          ),
        ),
      );
      onOpenSettings();
      return;
    }
    final opened = await controller.sendSos();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open your SMS app. Check that a messaging app is '
            'installed and try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = controller.settings;
    final listening = controller.listening;
    final starting = controller.starting;
    final liveSupported = controller.liveSupported;
    final error = controller.monitorError;
    final latest = controller.latestAlert;

    return Scaffold(
      appBar: AppBar(title: const Text('SafeAlert Deaf')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const DisclaimerBanner(),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Sound monitoring',
            icon: Icons.hearing_rounded,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusPill(
                    listening: listening,
                    starting: starting,
                  ),
                  Text(
                    liveSupported
                        ? 'Offline model • On-device'
                        : 'Live listening: Android only',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Listens for fire alarms, sirens, doorbells and baby cries '
                'using the bundled offline sound model.',
                style: TextStyle(
                  fontSize: 15,
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (starting || !liveSupported)
                      ? null
                      : controller.toggleListening,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(68),
                    backgroundColor: listening ? scheme.error : scheme.primary,
                    foregroundColor:
                        listening ? scheme.onError : scheme.onPrimary,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  icon: starting
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: scheme.onSurface,
                          ),
                        )
                      : Icon(
                          listening
                              ? Icons.stop_circle_rounded
                              : Icons.mic_rounded,
                          size: 28,
                        ),
                  label: Text(
                    starting
                        ? 'Starting…'
                        : listening
                            ? 'Stop listening'
                            : 'Start listening',
                  ),
                ),
              ),
              if (!liveSupported) ...[
                const SizedBox(height: 12),
                _InfoBox(
                  icon: Icons.devices_other_rounded,
                  background: scheme.secondaryContainer,
                  foreground: scheme.onSecondaryContainer,
                  text: 'Live sound detection runs in the Android app using '
                      'the bundled offline model. Use Test Mode to explore '
                      'alerts here.',
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: _InfoBox(
                    icon: Icons.error_outline_rounded,
                    background: scheme.errorContainer,
                    foreground: scheme.onErrorContainer,
                    text: error,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Microphone level',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<double>(
                valueListenable: controller.soundLevel,
                builder: (context, level, _) {
                  final value = listening ? level : 0.0;
                  return Semantics(
                    label: 'Microphone level',
                    value: '${(value * 100).round()} percent',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 12,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Audio is analysed in memory only — never recorded, '
                      'saved or uploaded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Latest detection',
            icon: Icons.notifications_active_rounded,
            children: [
              if (latest == null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No sounds detected yet. Start listening or try '
                        'Test Mode to see how alerts look and feel.',
                        style: TextStyle(
                          fontSize: 15,
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onOpenTest,
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Open Test Mode'),
                  ),
                ),
              ] else ...[
                LatestAlertCard(record: latest),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onOpenHistory,
                    icon: const Icon(Icons.history_rounded),
                    label: const Text('View history'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Emergency SOS',
            icon: Icons.emergency_share_rounded,
            subtitle: 'One tap opens your SMS app with a pre-filled message to '
                'your saved emergency contact. You still press Send in your '
                'SMS app.',
            children: [
              SosButton(
                key: const Key('sosButton'),
                settings: settings,
                onPressed: () => _handleSos(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.listening, required this.starting});

  final bool listening;
  final bool starting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    late final Color background;
    late final Color foreground;
    late final String label;
    late final IconData icon;

    if (starting) {
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
      label = 'Starting…';
      icon = Icons.hourglass_top_rounded;
    } else if (listening) {
      background = const Color(0xFF0B5D1E);
      foreground = Colors.white;
      label = 'Listening';
      icon = Icons.mic_rounded;
    } else {
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurfaceVariant;
      label = 'Not listening';
      icon = Icons.mic_off_rounded;
    }

    return Semantics(
      liveRegion: true,
      label: 'Monitoring status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.text,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
