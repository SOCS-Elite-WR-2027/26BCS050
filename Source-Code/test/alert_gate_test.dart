import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/services/alert_gate.dart';

void main() {
  group('AlertGate', () {
    late DateTime now;

    AlertGate buildGate() => AlertGate(
      cooldown: const Duration(seconds: 20),
      clock: () => now,
    );

    setUp(() {
      now = DateTime(2026, 12, 19, 10);
    });

    test('allows the first alert for each category', () {
      final gate = buildGate();
      expect(gate.tryAlert('siren'), isTrue);
      expect(gate.tryAlert('doorbell'), isTrue);
    });

    test('blocks repeats inside the cooldown', () {
      final gate = buildGate();
      expect(gate.tryAlert('siren'), isTrue);
      now = now.add(const Duration(seconds: 19));
      expect(gate.tryAlert('siren'), isFalse);
    });

    test('allows again once the cooldown elapsed', () {
      final gate = buildGate();
      gate.tryAlert('siren');
      now = now.add(const Duration(seconds: 20));
      expect(gate.tryAlert('siren'), isTrue);
    });

    test('cooldown is per category', () {
      final gate = buildGate();
      gate.tryAlert('siren');
      now = now.add(const Duration(seconds: 5));
      expect(gate.tryAlert('doorbell'), isTrue);
    });

    test('a changed cooldown applies immediately', () {
      final gate = buildGate();
      gate.tryAlert('siren');
      now = now.add(const Duration(seconds: 6));
      gate.cooldown = const Duration(seconds: 5);
      expect(gate.tryAlert('siren'), isTrue);
    });

    test('reset forgets previous alerts', () {
      final gate = buildGate();
      gate.tryAlert('siren');
      gate.reset();
      expect(gate.tryAlert('siren'), isTrue);
    });
  });
}
