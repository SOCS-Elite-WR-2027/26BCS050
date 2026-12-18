import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/app_settings.dart';
import 'package:safealert_deaf/services/audio_monitor.dart';
import 'package:safealert_deaf/services/classifier_stub.dart';
import 'package:safealert_deaf/services/detection_engine.dart';

void main() {
  test('unsupported platform reports a readable message without faking detections',
      () async {
    var detections = 0;
    final monitor = AudioMonitor(
      classifier: const UnsupportedSoundClassifier(),
      engine: DetectionEngine.fromSensitivity(DetectionSensitivity.medium),
      onDetection: (_) => detections++,
      onLevel: (_) {},
      onError: (_) {},
    );
    await expectLater(
      monitor.start(),
      throwsA(
        isA<AudioMonitorException>().having(
          (error) => error.message,
          'message',
          contains('Android app'),
        ),
      ),
    );
    expect(monitor.isRunning, isFalse);
    expect(detections, 0);
    await monitor.dispose();
  });
}
