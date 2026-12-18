import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/app.dart';
import 'package:safealert_deaf/models/app_settings.dart';
import 'package:safealert_deaf/models/sound_type.dart';
import 'package:safealert_deaf/screens/alert_overlay.dart';
import 'package:safealert_deaf/services/alert_feedback_service.dart';
import 'package:safealert_deaf/services/sms_service.dart';
import 'package:safealert_deaf/services/sound_classifier.dart';
import 'package:safealert_deaf/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeUnsupportedClassifier implements SoundClassifier {
  @override
  bool get isSupported => false;

  @override
  bool get isReady => false;

  @override
  Future<void> initialize() async {
    throw const ClassifierUnavailableException('Not supported in test');
  }

  @override
  Map<SoundType, double> classify(Float32List samples) => {};

  @override
  void dispose() {}
}

class FakeFeedback extends AlertFeedbackService {
  int startCalls = 0;
  int stopCalls = 0;
  AppSettings? lastSettings;
  SoundType? lastSound;

  @override
  Future<void> start({
    required AppSettings settings,
    required SoundType sound,
  }) async {
    startCalls++;
    lastSettings = settings;
    lastSound = sound;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

class FakeSms extends SmsService {
  int calls = 0;
  bool result = true;
  String? lastPhone;
  String? lastMessage;

  @override
  Future<bool> openSms({required String phone, required String message}) async {
    calls++;
    lastPhone = phone;
    lastMessage = message;
    return result;
  }
}

class Harness {
  Harness(this.controller, this.feedback, this.sms);

  final AppController controller;
  final FakeFeedback feedback;
  final FakeSms sms;
}

Future<Harness> createHarness({AppSettings? settings}) async {
  SharedPreferences.setMockInitialValues({});
  final feedback = FakeFeedback();
  final sms = FakeSms();
  final controller = AppController(
    classifier: _FakeUnsupportedClassifier(),
    feedback: feedback,
    sms: sms,
  );
  await controller.initialize();
  if (settings != null) {
    await controller.updateSettings(settings);
  }
  return Harness(controller, feedback, sms);
}

Future<void> pumpApp(WidgetTester tester, Harness harness) async {
  // Use a tall phone-like viewport so lazily built ListView sections (SOS,
  // Test Mode buttons, latest detection) are laid out without scrolling.
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(SafeAlertApp(controller: harness.controller));
  await tester.pumpAndSettle();
}

Future<void> tapNav(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home shows accessibility content, disclaimer and SOS',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);

    expect(find.text('SafeAlert Deaf'), findsOneWidget);
    expect(
      find.text(
        'Assistive prototype — not a replacement for certified emergency alert systems.',
      ),
      findsOneWidget,
    );
    expect(find.text('Start listening'), findsOneWidget);
    expect(find.text('Not listening'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);

    final startButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Start listening'),
    );
    expect(startButton.onPressed, isNull);
    expect(find.textContaining('Android app'), findsWidgets);
  });

  testWidgets('Bottom navigation switches between all four tabs',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);

    expect(find.byType(NavigationBar), findsOneWidget);

    await tapNav(tester, 'History');
    expect(find.text('No alerts yet'), findsOneWidget);

    await tapNav(tester, 'Test');
    expect(find.text('TEST MODE'), findsOneWidget);
    expect(
      find.textContaining('Simulated alerts only'),
      findsOneWidget,
    );
    expect(find.text('Simulate fire alarm'), findsOneWidget);
    expect(find.text('Simulate siren'), findsOneWidget);
    expect(find.text('Simulate doorbell'), findsOneWidget);
    expect(find.text('Simulate baby cry'), findsOneWidget);

    await tapNav(tester, 'Settings');
    expect(find.text('Vibration & visual alerts'), findsOneWidget);

    await tapNav(tester, 'Listen');
    expect(find.text('Sound monitoring'), findsOneWidget);
  });

  testWidgets('Test Mode simulation shows labelled overlay and TEST history',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);

    await tapNav(tester, 'Test');
    await tester.tap(find.text('Simulate fire alarm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('TEST ALERT — SIMULATED'), findsOneWidget);
    expect(find.text('Fire alarm'), findsOneWidget);
    expect(find.text('Simulated alert — not a real detection'), findsOneWidget);
    expect(find.textContaining('No microphone sound was detected'), findsOneWidget);
    expect(find.text('Dismiss alert'), findsOneWidget);

    expect(harness.feedback.startCalls, 1);
    expect(harness.feedback.lastSound, SoundType.fireAlarm);
    expect(harness.controller.history, hasLength(1));
    expect(harness.controller.history.first.isTest, isTrue);
    expect(harness.controller.activeAlert, isNotNull);

    await tester.tap(find.byKey(const Key('dismissAlertButton')));
    await tester.pumpAndSettle();

    expect(find.text('Dismiss alert'), findsNothing);
    expect(harness.controller.activeAlert, isNull);
    expect(harness.feedback.stopCalls, greaterThanOrEqualTo(1));

    await tapNav(tester, 'History');
    expect(find.text('1 saved alert • Stored only on this device'), findsOneWidget);
    expect(find.text('Fire alarm'), findsOneWidget);
    expect(find.text('TEST'), findsOneWidget);
    expect(
      find.text('Simulated test alert — not a real detection'),
      findsOneWidget,
    );
  });

  testWidgets('Live alert overlay shows LIVE badge, time and confidence',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);

    harness.controller.debugRecordLiveDetection(SoundType.siren, 0.87);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final overlay = find.byType(AlertOverlay);
    expect(find.text('LIVE DETECTION'), findsOneWidget);
    expect(find.descendant(of: overlay, matching: find.text('Siren')), findsOneWidget);
    expect(
      find.descendant(of: overlay, matching: find.textContaining('Detected at')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: overlay, matching: find.textContaining('Confidence 87%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: overlay, matching: find.textContaining('Simulated')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('dismissAlertButton')));
    await tester.pumpAndSettle();

    expect(harness.controller.history.first.source.name, 'live');
    expect(find.text('LIVE'), findsOneWidget);
  });

  testWidgets('One-tap SOS opens SMS with saved contact and message',
      (tester) async {
    final harness = await createHarness(
      settings: const AppSettings(
        contactName: 'Amara',
        contactPhone: '+91 98765 43210',
        sosMessage: 'Help me now.',
      ),
    );
    await pumpApp(tester, harness);

    final sosFinder = find.byKey(const Key('sosButton'));
    await tester.ensureVisible(sosFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tap to text Amara'), findsOneWidget);

    await tester.tap(sosFinder);
    await tester.pumpAndSettle();

    expect(harness.sms.calls, 1);
    expect(harness.sms.lastPhone, '+91 98765 43210');
    expect(harness.sms.lastMessage, 'Help me now.');
  });

  testWidgets('SOS without a contact explains and opens Settings',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);

    final sosFinder = find.byKey(const Key('sosButton'));
    await tester.ensureVisible(sosFinder);
    await tester.pumpAndSettle();
    await tester.tap(sosFinder);
    await tester.pumpAndSettle();

    expect(harness.sms.calls, 0);
    expect(
      find.text('Add an emergency contact in Settings to use SOS.'),
      findsOneWidget,
    );
    expect(find.text('Vibration & visual alerts'), findsOneWidget);
    // Let the SnackBar timer finish before the test ends.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('SOS launch failure shows a helpful message', (tester) async {
    final harness = await createHarness(
      settings: const AppSettings(
        contactName: 'Alex',
        contactPhone: '5551234',
      ),
    );
    harness.sms.result = false;
    await pumpApp(tester, harness);

    final sosFinder = find.byKey(const Key('sosButton'));
    await tester.ensureVisible(sosFinder);
    await tester.pumpAndSettle();
    await tester.tap(sosFinder);
    await tester.pumpAndSettle();

    expect(harness.sms.calls, 1);
    expect(
      find.textContaining('Could not open your SMS app'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('Settings edits contact details and toggles persist',
      (tester) async {
    final harness = await createHarness();
    await pumpApp(tester, harness);
    await tapNav(tester, 'Settings');

    await tester.tap(find.text('Vibration alerts'));
    await tester.pumpAndSettle();
    expect(harness.controller.settings.vibrationEnabled, isFalse);

    await tester.ensureVisible(find.text('High contrast colors'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High contrast colors'));
    await tester.pumpAndSettle();
    expect(harness.controller.settings.highContrast, isTrue);

    final phoneFinder = find.byKey(const Key('contactPhoneField'));
    await tester.scrollUntilVisible(
      phoneFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(phoneFinder, '+91 98765 43210');
    await tester.pumpAndSettle();
    expect(harness.controller.settings.cleanedPhone, '919876543210');
    expect(harness.controller.settings.hasContact, isTrue);

    final nameFinder = find.byKey(const Key('contactNameField'));
    await tester.enterText(nameFinder, 'Amara');
    await tester.pumpAndSettle();
    expect(harness.controller.settings.contactName, 'Amara');

    await tester.enterText(phoneFinder, '12');
    await tester.pumpAndSettle();
    expect(harness.controller.settings.isPhoneValid, isFalse);
    expect(
      find.text('Enter a valid phone number (3–15 digits).'),
      findsOneWidget,
    );
  });

  testWidgets('Dark theme and high contrast render correctly', (tester) async {
    final harness = await createHarness(
      settings: const AppSettings(
        themeMode: AppThemeMode.dark,
        highContrast: true,
      ),
    );
    await pumpApp(tester, harness);

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).colorScheme.brightness, Brightness.dark);
    expect(find.text('SafeAlert Deaf'), findsOneWidget);
  });

  testWidgets('History supports delete one and clear all', (tester) async {
    final harness = await createHarness(
      settings: const AppSettings(visualAlertsEnabled: false),
    );
    await pumpApp(tester, harness);

    await harness.controller.simulateAlert(SoundType.fireAlarm);
    await harness.controller.simulateAlert(SoundType.babyCry);
    await tester.pumpAndSettle();
    expect(harness.controller.activeAlert, isNull);

    await tapNav(tester, 'History');
    expect(find.text('2 saved alerts • Stored only on this device'), findsOneWidget);
    expect(find.text('Fire alarm'), findsOneWidget);
    expect(find.text('Baby cry'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Baby cry alert'));
    await tester.pumpAndSettle();
    expect(find.text('1 saved alert • Stored only on this device'), findsOneWidget);
    expect(find.text('Baby cry'), findsNothing);

    await tester.tap(find.byTooltip('Clear all history'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all alerts?'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('No alerts yet'), findsOneWidget);
    expect(harness.controller.history, isEmpty);
  });

  testWidgets('Visual alerts off: test simulation vibrates and logs only',
      (tester) async {
    final harness = await createHarness(
      settings: const AppSettings(visualAlertsEnabled: false),
    );
    await pumpApp(tester, harness);
    await tapNav(tester, 'Test');

    expect(
      find.textContaining('Full-screen visual alerts are turned off'),
      findsOneWidget,
    );
    await tester.tap(find.text('Simulate doorbell'));
    await tester.pumpAndSettle();

    expect(find.text('Dismiss alert'), findsNothing);
    expect(harness.controller.activeAlert, isNull);
    expect(harness.controller.history, hasLength(1));
    expect(harness.controller.history.first.sound, SoundType.doorbell);
    expect(harness.controller.history.first.isTest, isTrue);
    expect(harness.feedback.startCalls, 1);
  });
}
