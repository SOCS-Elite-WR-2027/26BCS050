import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../models/alert_record.dart';
import '../models/app_settings.dart';
import '../utils/formatters.dart';
import '../widgets/sound_badge.dart';

/// Full-screen, high-contrast alert shown above the app shell. Motion is a
/// gentle fade/scale (never rapid strobe) and can be disabled by the system
/// "remove animations" setting.
class AlertOverlay extends StatefulWidget {
  const AlertOverlay({
    super.key,
    required this.record,
    required this.settings,
    required this.onDismiss,
    required this.onSos,
  });

  final AlertRecord record;
  final AppSettings settings;
  final Future<void> Function() onDismiss;
  final Future<bool> Function() onSos;

  @override
  State<AlertOverlay> createState() => _AlertOverlayState();
}

class _AlertOverlayState extends State<AlertOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool _sosBusy = false;
  String? _sosFeedback;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: widget.settings.pulseSpeed.halfCycle,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (reduceMotion) {
        _pulse.value = 0.5;
      } else {
        _pulse.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _handleSos() async {
    if (_sosBusy) return;
    setState(() {
      _sosBusy = true;
      _sosFeedback = null;
    });
    final opened = await widget.onSos();
    if (!mounted) return;
    setState(() {
      _sosBusy = false;
      _sosFeedback = opened
          ? null
          : 'Could not open your SMS app. Please check that a messaging app '
              'is installed and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    final type = record.sound;
    final background = type.color;
    final isTest = record.isTest;
    final settings = widget.settings;
    final contactName = settings.contactName.trim();
    final sosTarget = contactName.isNotEmpty
        ? contactName
        : settings.contactPhone;

    final semanticsLabel = isTest
        ? 'Test alert. Simulated ${type.label} alert, not a real sound detection. Triggered at ${formatDateTime(record.timestamp)}.'
        : '${type.label} detected at ${formatDateTime(record.timestamp)}. Confidence ${formatConfidence(record.confidence)}.';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onDismiss();
      },
      child: Material(
        color: background,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48)
                        .clamp(0.0, 100000.0)
                        .toDouble(),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: SourceBadge(
                              source: record.source,
                              large: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            formatTime(record.timestamp),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Semantics(
                        liveRegion: true,
                        container: true,
                        label: semanticsLabel,
                        child: ExcludeSemantics(
                          child: AnimatedBuilder(
                            animation: _pulse,
                            builder: (context, child) {
                              final eased =
                                  Curves.easeInOut.transform(_pulse.value);
                              final opacity = lerpDouble(
                                AlertPulseSpeed.minOpacity,
                                1.0,
                                eased,
                              )!;
                              final scale = lerpDouble(
                                AlertPulseSpeed.minScale,
                                1.0,
                                eased,
                              )!;
                              return Opacity(
                                opacity: opacity,
                                child: Transform.scale(
                                  scale: scale,
                                  child: child,
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Container(
                                  width: 168,
                                  height: 168,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    type.icon,
                                    size: 104,
                                    color: background,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  type.label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 44,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  isTest
                                      ? 'Simulated alert — not a real detection'
                                      : 'Detected at ${formatTime(record.timestamp)}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isTest
                                      ? 'Triggered from Test Mode at '
                                          '${formatDateTime(record.timestamp)}. '
                                          'No microphone sound was detected.'
                                      : 'Confidence ${formatConfidence(record.confidence)} • '
                                          '${formatDateTime(record.timestamp)}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_sosFeedback != null) ...[
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  _sosFeedback!,
                                  style: const TextStyle(
                                    color: Color(0xFF7A1A00),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          FilledButton.icon(
                            key: const Key('dismissAlertButton'),
                            onPressed: widget.onDismiss,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: background,
                              minimumSize: const Size.fromHeight(72),
                              textStyle: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(Icons.check_circle_rounded, size: 30),
                            label: const Text('Dismiss alert'),
                          ),
                          if (settings.hasContact) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _sosBusy ? null : _handleSos,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                disabledForegroundColor:
                                    Colors.white.withValues(alpha: 0.6),
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                minimumSize: const Size.fromHeight(64),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: _sosBusy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.sos_rounded, size: 28),
                              label: Text('SOS — Text $sosTarget'),
                            ),
                          ],
                          const SizedBox(height: 14),
                          const Text(
                            'SafeAlert Deaf assistive prototype — not a '
                            'certified emergency alert system.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
