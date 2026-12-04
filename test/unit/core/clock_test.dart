import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/clock.dart';

class _Clock implements Clock {
  const _Clock(this.now);

  final DateTime now;

  @override
  DateTime nowUtc() => now;
}

void main() {
  test('local date rolls over at 17:00 UTC (00:00 Jakarta)', () {
    expect(
      jakartaDate(DateTime.utc(2026, 3, 9, 16, 59, 59, 999)),
      DateTime.utc(2026, 3, 9),
    );
    expect(
      jakartaDate(DateTime.utc(2026, 3, 9, 17)),
      DateTime.utc(2026, 3, 10),
    );
  });

  test('local date crosses month, year and leap day', () {
    expect(jakartaDate(DateTime.utc(2026, 12, 31, 18)), DateTime.utc(2027));
    expect(
      jakartaDate(DateTime.utc(2028, 2, 28, 20)),
      DateTime.utc(2028, 2, 29),
    );
  });

  test('local date does not depend on the device time zone', () {
    final instant = DateTime.utc(2026, 3, 9, 17);
    expect(jakartaDate(instant.toLocal()), DateTime.utc(2026, 3, 10));
  });

  test('Clock.today uses the injected time', () {
    expect(
      _Clock(DateTime.utc(2026, 5, 1, 23)).today(),
      DateTime.utc(2026, 5, 2),
    );
  });

  test(
    'O-06 the Pacific date turns at 07:00 UTC in summer, 08:00 in winter',
    () {
      for (final (instant, date) in [
        (DateTime.utc(2026, 12, 4, 7, 59), DateTime.utc(2026, 12, 3)),
        (DateTime.utc(2026, 12, 4, 8), DateTime.utc(2026, 12, 4)),
        (DateTime.utc(2026, 7, 1, 6, 59), DateTime.utc(2026, 6, 30)),
        (DateTime.utc(2026, 7, 1, 7), DateTime.utc(2026, 7, 1)),
        // Daylight saving in 2026: 8 March to 1 November.
        (DateTime.utc(2026, 3, 8, 7, 59), DateTime.utc(2026, 3, 7)),
        (DateTime.utc(2026, 3, 9, 7), DateTime.utc(2026, 3, 9)),
        (DateTime.utc(2026, 11, 1, 7), DateTime.utc(2026, 11, 1)),
        (DateTime.utc(2026, 11, 2, 7, 59), DateTime.utc(2026, 11, 1)),
        // 2027: from 14 March.
        (DateTime.utc(2027, 3, 13, 7, 30), DateTime.utc(2027, 3, 12)),
        (DateTime.utc(2027, 3, 15, 7), DateTime.utc(2027, 3, 15)),
      ]) {
        expect(pacificDate(instant), date, reason: '$instant');
      }
    },
  );
}
