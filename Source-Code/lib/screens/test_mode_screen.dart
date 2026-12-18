import 'package:material_ui/material_ui.dart';

import '../models/sound_type.dart';
import '../state/app_controller.dart';
import '../widgets/alert_card.dart';

/// Test Mode tab: clearly labelled simulations that demonstrate the alert
/// experience without pretending to be real microphone detections.
class TestModeScreen extends StatelessWidget {
  const TestModeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = controller.settings;
    final contactName = settings.contactName.trim();
    final contactLabel = settings.hasContact
        ? (contactName.isNotEmpty
            ? '$contactName (${settings.contactPhone})'
            : settings.contactPhone)
        : 'No emergency contact saved — add one in Settings';

    return Scaffold(
      appBar: AppBar(title: const Text('Test mode')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Semantics(
            container: true,
            label:
                'Test Mode. Simulated alerts only. These are not real sound detections and no microphone is used here.',
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE08A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF6B4A00),
                  width: 2.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.science_rounded,
                    color: Colors.black,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'TEST MODE',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Simulated alerts only — these are NOT real sound '
                          'detections. No microphone is used here.',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tap a sound to preview how SafeAlert Deaf alerts you with your '
            'current vibration and visual alert settings. Test alerts are '
            'saved in History with a TEST badge.',
            style: TextStyle(
              fontSize: 15,
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          if (!settings.visualAlertsEnabled) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: scheme.onSecondaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Full-screen visual alerts are turned off in Settings, '
                      'so test alerts will only vibrate and appear in '
                      'History.',
                      style: TextStyle(
                        color: scheme.onSecondaryContainer,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          for (final type in SoundType.values) ...[
            _SimulateButton(
              type: type,
              onPressed: () => controller.simulateAlert(type),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          SectionCard(
            title: 'SOS message preview',
            icon: Icons.sms_outlined,
            subtitle: 'Preview only — nothing is sent or opened from here.',
            children: [
              Text(
                'To: $contactLabel',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  settings.effectiveSosMessage,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'On the Listen screen, tapping SOS opens your SMS app with '
                'this message pre-filled. You still press Send there.',
                style: TextStyle(
                  fontSize: 13,
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimulateButton extends StatelessWidget {
  const _SimulateButton({required this.type, required this.onPressed});

  final SoundType type;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          'Simulate ${type.label} alert. Test only, not a real sound detection.',
      child: ExcludeSemantics(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: type.color,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(88),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Row(
            children: [
              Icon(type.icon, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Simulate ${type.label.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Test alert only • ${type.description}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.play_circle_outline_rounded, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
