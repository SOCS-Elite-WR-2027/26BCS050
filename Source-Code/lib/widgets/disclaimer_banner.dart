import 'package:material_ui/material_ui.dart';

/// Persistent safety disclaimer required by the product brief.
class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key, this.margin});

  final EdgeInsetsGeometry? margin;

  static const String text =
      'Assistive prototype — not a replacement for certified emergency alert '
      'systems.';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label:
          'Important: SafeAlert Deaf is an assistive prototype, not a replacement for certified emergency alert systems.',
      child: Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.tertiary, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.health_and_safety_outlined,
              color: scheme.onTertiaryContainer,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: scheme.onTertiaryContainer,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
