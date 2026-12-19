import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/core/time_format.dart';

void main() {
  group('TimeFormat', () {
    final time = DateTime(2026, 12, 19, 9, 5, 3);

    test('formats a clock time with leading zeros', () {
      expect(TimeFormat.clock(time), '09:05:03');
    });

    test('formats a full date and time', () {
      expect(TimeFormat.dateTime(time), '19 Dec 2026, 09:05');
    });

    test('formats relative times', () {
      expect(
        TimeFormat.relative(
          time,
          now: time.add(const Duration(seconds: 30)),
        ),
        'just now',
      );
      expect(
        TimeFormat.relative(
          time,
          now: time.add(const Duration(minutes: 5)),
        ),
        '5 min ago',
      );
      expect(
        TimeFormat.relative(
          time,
          now: time.add(const Duration(hours: 3)),
        ),
        '3 h ago',
      );
      expect(
        TimeFormat.relative(
          time,
          now: time.add(const Duration(days: 2)),
        ),
        '19 Dec',
      );
    });
  });
}
