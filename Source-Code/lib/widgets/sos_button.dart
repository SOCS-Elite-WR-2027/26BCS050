import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';

/// Prominent one-gesture SOS button. A single tap opens the SMS app with a
/// pre-filled message to the saved emergency contact.
class SosButton extends StatelessWidget {
  const SosButton({
    super.key,
    required this.settings,
    required this.onPressed,
    this.busy = false,
  });

  final AppSettings settings;
  final VoidCallback onPressed;
  final bool busy;

  static const Color sosColor = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final hasContact = settings.hasContact;
    final name = settings.contactName.trim();
    final target = hasContact
        ? (name.isNotEmpty ? name : settings.contactPhone)
        : 'emergency contact';
    final subtitle = hasContact
        ? 'Tap to text $target — opens your SMS app'
        : 'Tap to add an emergency contact in Settings';
    final semanticsLabel = hasContact
        ? 'Emergency SOS. One tap opens your SMS app with a pre-filled message to $target.'
        : 'Emergency SOS. No emergency contact saved. Opens Settings to add one.';

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: sosColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: sosColor.withValues(alpha: 0.5),
            minimumSize: const Size.fromHeight(96),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sos_rounded,
                  color: sosColor,
                  size: 36,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SOS',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.sms_rounded, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
