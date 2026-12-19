import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safealert_deaf/models/sound_category.dart';
import 'package:safealert_deaf/models/sound_detection.dart';
import 'package:safealert_deaf/widgets/alert_banner.dart';

Widget wrap(Widget child) => MaterialApp(
  theme: ThemeData(useMaterial3: true),
  home: Scaffold(body: child),
);

void main() {
  final timestamp = DateTime(2026, 12, 19, 14, 7, 32);

  testWidgets('shows a real detection with time and confidence', (
    tester,
  ) async {
    var dismissed = false;
    await tester.pumpWidget(
      wrap(
        AlertBanner(
          detection: SoundDetection(
            category: SoundCategory.fireAlarm,
            confidence: 0.87,
            timestamp: timestamp,
          ),
          isTest: false,
          onDismiss: () => dismissed = true,
        ),
      ),
    );

    expect(find.text('Fire alarm'), findsOneWidget);
    expect(find.text('Detected at 14:07:32'), findsOneWidget);
    expect(find.text('87% confidence'), findsOneWidget);
    expect(find.text('Saved to history'), findsOneWidget);
    expect(find.text('TEST'), findsNothing);

    await tester.tap(find.byTooltip('Dismiss alert'));
    expect(dismissed, isTrue);
  });

  testWidgets('clearly labels a test preview', (tester) async {
    await tester.pumpWidget(
      wrap(
        AlertBanner(
          detection: SoundDetection(
            category: SoundCategory.doorbell,
            confidence: 1,
            timestamp: timestamp,
            isTest: true,
          ),
          isTest: true,
          onDismiss: () {},
        ),
      ),
    );

    expect(find.text('Doorbell'), findsOneWidget);
    expect(find.text('TEST'), findsOneWidget);
    expect(find.textContaining('no sound was detected'), findsOneWidget);
    expect(find.text('Not saved'), findsOneWidget);
  });

  testWidgets('renders nothing without a detection', (tester) async {
    await tester.pumpWidget(
      wrap(
        AlertBanner(detection: null, isTest: false, onDismiss: () {}),
      ),
    );
    expect(find.byType(AlertBanner), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });
}
