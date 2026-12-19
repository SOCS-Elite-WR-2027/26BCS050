import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'level_meter.dart';

/// Primary monitoring control: status, live microphone activity and the
/// one-tap start/stop action.
class MonitoringCard extends StatelessWidget {
  const MonitoringCard({
    super.key,
    required this.status,
    required this.statusMessage,
    required this.level,
    required this.backgroundServiceRunning,
    required this.backgroundMonitoringEnabled,
    required this.onStartStop,
  });

  final MonitorStatus status;
  final String? statusMessage;
  final double level;
  final bool backgroundServiceRunning;
  final bool backgroundMonitoringEnabled;
  final VoidCallback onStartStop;

  bool get _isMonitoring =>
      status == MonitorStatus.starting ||
      status == MonitorStatus.listening ||
      status == MonitorStatus.interrupted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (title, icon, color) = _presentation(scheme);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isMonitoring) ...<Widget>[
              const SizedBox(height: 18),
              LevelMeter(level: level),
              const SizedBox(height: 12),
              _BackgroundStatus(
                running: backgroundServiceRunning,
                enabled: backgroundMonitoringEnabled,
              ),
            ],
            if (statusMessage != null) ...<Widget>[
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: _isMonitoring
                  ? OutlinedButton.icon(
                      onPressed:
                          status == MonitorStatus.starting ? null : onStartStop,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Stop monitoring'),
                    )
                  : FilledButton.icon(
                      onPressed:
                          status == MonitorStatus.starting ? null : onStartStop,
                      icon: const Icon(Icons.mic_rounded),
                      label: Text(
                        status == MonitorStatus.starting
                            ? 'Starting...'
                            : 'Start monitoring',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String get _subtitle {
    switch (status) {
      case MonitorStatus.idle:
        return 'Tap once to begin continuous sound recognition.';
      case MonitorStatus.starting:
        return 'Loading the on-device model and microphone...';
      case MonitorStatus.listening:
        return 'SafeAlert is recognising urgent sounds automatically.';
      case MonitorStatus.interrupted:
        return 'Some monitoring stopped. Check the message below.';
      case MonitorStatus.error:
        return 'Monitoring is not running right now.';
    }
  }

  (String, IconData, Color) _presentation(ColorScheme scheme) {
    switch (status) {
      case MonitorStatus.idle:
        return ('Not monitoring', Icons.mic_off_rounded, scheme.onSurfaceVariant);
      case MonitorStatus.starting:
        return ('Starting...', Icons.mic_rounded, scheme.primary);
      case MonitorStatus.listening:
        return ('Listening for sounds', Icons.mic_rounded, scheme.primary);
      case MonitorStatus.interrupted:
        return (
          'Monitoring interrupted',
          Icons.warning_amber_rounded,
          scheme.error,
        );
      case MonitorStatus.error:
        return ('Monitoring error', Icons.error_outline_rounded, scheme.error);
    }
  }
}

class _BackgroundStatus extends StatelessWidget {
  const _BackgroundStatus({required this.running, required this.enabled});

  final bool running;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final IconData icon;
    final String text;
    final Color color;
    if (!enabled) {
      icon = Icons.notifications_off_outlined;
      text = 'Background monitoring is turned off in Settings';
      color = scheme.onSurfaceVariant;
    } else if (running) {
      icon = Icons.notifications_active_outlined;
      text = 'Background service active - keeps listening when locked';
      color = scheme.primary;
    } else {
      icon = Icons.notifications_off_outlined;
      text = 'Background service inactive - monitoring only while open';
      color = scheme.error;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
