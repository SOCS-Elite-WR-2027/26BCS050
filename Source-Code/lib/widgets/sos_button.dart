import 'package:material_ui/material_ui.dart';

/// One-gesture SOS: opens the messaging app with a pre-filled emergency text.
class SosButton extends StatelessWidget {
  const SosButton({
    super.key,
    required this.contactName,
    required this.contactPhone,
    required this.onPressed,
  });

  final String contactName;
  final String contactPhone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasContact = contactPhone.trim().isNotEmpty;
    return Semantics(
      button: true,
      label: 'Emergency SOS',
      hint: hasContact
          ? 'Opens a pre-filled emergency text message to $contactName'
          : 'Opens the emergency contact setup',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.errorContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.error.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                  minimumSize: const Size.fromHeight(64),
                ),
                icon: const Icon(Icons.sos_rounded, size: 30),
                label: const Text('Emergency SOS'),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  hasContact
                      ? Icons.sms_outlined
                      : Icons.person_add_alt_1_outlined,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasContact
                        ? 'Opens a pre-filled text to ${contactName.isEmpty ? contactPhone : contactName}.'
                        : 'No emergency contact saved yet. Add one in Settings to use SOS.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
