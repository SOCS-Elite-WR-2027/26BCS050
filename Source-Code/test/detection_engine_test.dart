import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/models/app_settings.dart';
import 'package:safealert_deaf/models/sound_type.dart';
import 'package:safealert_deaf/services/detection_engine.dart';

void main() {
  final t0 = DateTime(2026, 12, 17, 10, 0, 0);
  const loud = 0.05;

  DetectionEngine engine() => DetectionEngine(
        threshold: 0.35,
        requiredConsecutive: 2,
        cooldown: const Duration(seconds: 12),
        globalCooldown: const Duration(seconds: 3),
      );

  Map<SoundType, double> scores({SoundType? type, double value = 0}) {
    return {
      for (final t in SoundType.values) t: t == type ? value : 0.0,
    };
  }

  test('requires consecutive frames above threshold', () {
    final e = engine();
    final first = e.process(
      scores: scores(type: SoundType.fireAlarm, value: 0.9),
      rms: loud,
      now: t0,
    );
    expect(first, isNull);

    final second = e.process(
      scores: scores(type: SoundType.fireAlarm, value: 0.8),
      rms: loud,
      now: t0.add(const Duration(milliseconds: 500)),
    );
    expect(second, isNotNull);
    expect(second!.sound, SoundType.fireAlarm);
    expect(second.confidence, closeTo(0.8, 1e-9));
    expect(second.timestamp, t0.add(const Duration(milliseconds: 500)));
  });

  test('a frame below threshold resets the streak', () {
    final e = engine();
    expect(
      e.process(
        scores: scores(type: SoundType.siren, value: 0.9),
        rms: loud,
        now: t0,
      ),
      isNull,
    );
    expect(
      e.process(
        scores: scores(type: SoundType.siren, value: 0.2),
        rms: loud,
        now: t0.add(const Duration(milliseconds: 500)),
      ),
      isNull,
    );
    expect(
      e.process(
        scores: scores(type: SoundType.siren, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(milliseconds: 1000)),
      ),
      isNull,
    );
    expect(
      e.process(
        scores: scores(type: SoundType.siren, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(milliseconds: 1500)),
      ),
      isNotNull,
    );
  });

  test('silence windows are ignored and reset streaks', () {
    final e = engine();
    e.process(
      scores: scores(type: SoundType.doorbell, value: 0.9),
      rms: loud,
      now: t0,
    );
    final silent = e.process(
      scores: scores(type: SoundType.doorbell, value: 0.9),
      rms: 0.0001,
      now: t0.add(const Duration(milliseconds: 500)),
    );
    expect(silent, isNull);
    // Streak was cleared by silence, so one loud frame is not enough.
    expect(
      e.process(
        scores: scores(type: SoundType.doorbell, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(milliseconds: 1000)),
      ),
      isNull,
    );
  });

  test('cooldown suppresses repeats of the same sound until it expires', () {
    final e = engine();
    DetectionResult? feed(DateTime time) {
      e.process(
        scores: scores(type: SoundType.babyCry, value: 0.9),
        rms: loud,
        now: time.subtract(const Duration(milliseconds: 500)),
      );
      return e.process(
        scores: scores(type: SoundType.babyCry, value: 0.9),
        rms: loud,
        now: time,
      );
    }

    expect(feed(t0.add(const Duration(seconds: 1))), isNotNull);
    expect(feed(t0.add(const Duration(seconds: 5))), isNull);
    expect(feed(t0.add(const Duration(seconds: 10))), isNull);
    expect(feed(t0.add(const Duration(seconds: 13))), isNotNull);
  });

  test('global cooldown spaces out different sounds', () {
    final e = engine();
    DetectionResult? feed(SoundType type, DateTime time) {
      e.process(
        scores: scores(type: type, value: 0.9),
        rms: loud,
        now: time.subtract(const Duration(milliseconds: 500)),
      );
      return e.process(
        scores: scores(type: type, value: 0.9),
        rms: loud,
        now: time,
      );
    }

    expect(feed(SoundType.fireAlarm, t0.add(const Duration(seconds: 1))), isNotNull);
    // Different sound, but only 1s later -> blocked by global cooldown.
    expect(feed(SoundType.siren, t0.add(const Duration(seconds: 2))), isNull);
    // After global cooldown (3s) the different sound is accepted.
    expect(feed(SoundType.siren, t0.add(const Duration(seconds: 4))), isNotNull);
  });

  test('picks the strongest confirmed sound', () {
    final e = engine();
    final both = {
      for (final t in SoundType.values) t: 0.0,
      SoundType.doorbell: 0.55,
      SoundType.babyCry: 0.92,
    };
    e.process(scores: both, rms: loud, now: t0);
    final result = e.process(
      scores: both,
      rms: loud,
      now: t0.add(const Duration(milliseconds: 500)),
    );
    expect(result, isNotNull);
    expect(result!.sound, SoundType.babyCry);
    expect(result.confidence, closeTo(0.92, 1e-9));
  });

  test('reset clears streaks and cooldowns', () {
    final e = engine();
    e.process(
      scores: scores(type: SoundType.fireAlarm, value: 0.9),
      rms: loud,
      now: t0,
    );
    expect(
      e.process(
        scores: scores(type: SoundType.fireAlarm, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(milliseconds: 500)),
      ),
      isNotNull,
    );
    e.reset();
    expect(
      e.process(
        scores: scores(type: SoundType.fireAlarm, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(seconds: 1)),
      ),
      isNull,
    );
    expect(
      e.process(
        scores: scores(type: SoundType.fireAlarm, value: 0.9),
        rms: loud,
        now: t0.add(const Duration(seconds: 2)),
      ),
      isNotNull,
    );
  });

  test('sensitivity factory configures threshold and streak', () {
    final low = DetectionEngine.fromSensitivity(DetectionSensitivity.low);
    final medium = DetectionEngine.fromSensitivity(DetectionSensitivity.medium);
    final high = DetectionEngine.fromSensitivity(DetectionSensitivity.high);
    expect(low.threshold, greaterThan(medium.threshold));
    expect(high.threshold, lessThan(medium.threshold));
    expect(low.requiredConsecutive, 3);
    expect(medium.requiredConsecutive, 2);
    expect(high.requiredConsecutive, 2);
  });
}
