import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safealert_deaf/app.dart';
import 'package:safealert_deaf/models/sound_category.dart';
import 'package:safealert_deaf/services/alert_gate.dart';
import 'package:safealert_deaf/services/alert_service.dart';
import 'package:safealert_deaf/services/background_monitor.dart';
import 'package:safealert_deaf/services/emergency_service.dart';
import 'package:safealert_deaf/services/sound_matcher.dart';
import 'package:safealert_deaf/services/sound_monitor.dart';
import 'package:safealert_deaf/services/storage_service.dart';
import 'package:safealert_deaf/services/yamnet_classifier.dart';
import 'package:safealert_deaf/screens/settings_screen.dart';
import 'package:safealert_deaf/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeClassifier implements SoundClassifier {
  @override
  Future<void> load() async {}

  @override
  int get windowSamples => 15600;

  @override
  List<String> get labels => const <String>[];

  @override
  bool get isReady => true;

  @override
  List<double> classify(Float32List waveform) => List<double>.filled(521, 0);

  @override
  Future<void> dispose() async {}
}

class _FakeAlerts implements AlertNotifier {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> vibrateFor(SoundCategory category) async {}

  @override
  Future<void> cancel() async {}
}

void main() {
  testWidgets('shell starts on Home and navigates to History and Settings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = StorageService(await SharedPreferences.getInstance());
    final gate = AlertGate();
    final state = AppState(
      storage: storage,
      monitor: SoundMonitor(
        classifier: _FakeClassifier(),
        matcher: SoundMatcher(const <String>[]),
        gate: gate,
      ),
      gate: gate,
      background: BackgroundMonitor(),
      alerts: _FakeAlerts(),
      emergency: const EmergencyService(),
    );

    await tester.pumpWidget(SafeAlertApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('SafeAlert Deaf'), findsOneWidget);
    expect(find.text('Not monitoring'), findsOneWidget);
    expect(find.text('Start monitoring'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Test alert mode'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No alerts yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Sensitivity'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Emergency contact'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Emergency contact'), findsOneWidget);
  });
}
