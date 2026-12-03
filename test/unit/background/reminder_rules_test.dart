// D-07 reminder rules with a fake clock. Asia/Jakarta is UTC+7, so 18:00 there
// is 11:00 UTC.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/background/reminder_rules.dart';

import '../../support/record_app.dart';

void main() {
  const evening = 18 * 60;
  final clock = MovingClock();

  /// The moment of [hour]:[minute] in Jakarta on [day] March 2026.
  DateTime at(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, day, hour - 7, minute);

  group('D-07 evening reminder', () {
    bool due({bool lacking = true, DateTime? reminded, int time = evening}) =>
        eveningReminderDue(
          now: clock.nowUtc(),
          minute: time,
          anyLacking: lacking,
          lastReminded: reminded,
        );

    test('from the reminder time until midnight', () {
      clock.now = at(10, 17, 59);
      expect(due(), isFalse);
      clock.now = at(10, 18);
      expect(due(), isTrue);
      clock.now = at(10, 23, 59);
      expect(due(), isTrue);
      clock.now = at(11, 0); // delayed past midnight
      expect(due(), isFalse);
    });

    test('not when everything is recorded', () {
      clock.now = at(10, 19);
      expect(due(lacking: false), isFalse);
    });

    test('once a day', () {
      clock.now = at(10, 19);
      expect(due(reminded: DateTime.utc(2026, 3, 10)), isFalse);
      expect(due(reminded: DateTime.utc(2026, 3, 9)), isTrue);
    });

    test("follows the farmer's time", () {
      clock.now = at(10, 16, 30);
      expect(due(time: 16 * 60 + 30), isTrue);
      expect(due(time: 16 * 60 + 31), isFalse);
    });
  });

  group('D-07 next run', () {
    test('today while the time is ahead, else tomorrow', () {
      expect(nextRun(at(10, 9), evening), at(10, 18));
      expect(nextRun(at(10, 18), evening), at(11, 18));
      expect(nextRun(at(10, 23), evening), at(11, 18));
      // 06:00 in Jakarta is still the day before in UTC.
      expect(nextRun(at(10, 6), evening), at(10, 18));
    });

    test('a run a moment early does not ask for itself again', () {
      final early = at(10, 18).subtract(const Duration(seconds: 1));
      expect(nextRun(early, evening), at(11, 18));
    });

    test('midnight is a time like any other', () {
      expect(nextRun(at(10, 12), 0), at(11, 0));
    });
  });

  test('D-07 a run asked for in whole seconds is still due', () {
    // 10:00:00.700, and the phone keeps only the whole seconds of the wait.
    final now = at(10, 10).add(const Duration(milliseconds: 700));
    final target = nextRun(now, evening);
    final delay = jobDelay(target, now);
    expect(delay, const Duration(hours: 8));
    clock.now = now.add(Duration(seconds: delay.inSeconds));
    expect(
      eveningReminderDue(
        now: clock.nowUtc(),
        minute: evening,
        anyLacking: true,
        lastReminded: null,
      ),
      isTrue,
    );
    // An exact number of seconds is not lengthened.
    expect(jobDelay(at(10, 18), at(10, 10)), const Duration(hours: 8));
  });

  group('D-07 backup reminder', () {
    bool due({required int since, int? reminded, DateTime? now}) {
      clock.now = now ?? at(20, 18);
      return backupReminderDue(
        now: clock.nowUtc(),
        minute: evening,
        since: DateTime.utc(2026, 3, since),
        lastReminded: reminded == null ? null : DateTime.utc(2026, 3, reminded),
        afterDays: 7,
      );
    }

    test('not before the reminder time', () {
      expect(due(since: 1, now: at(20, 17, 59)), isFalse);
      expect(due(since: 1, now: at(21, 0)), isFalse); // delayed past midnight
    });

    test('after seven days without a backup', () {
      expect(due(since: 14), isFalse);
      expect(due(since: 13), isTrue);
    });

    test('again only seven days after the last reminder', () {
      expect(due(since: 1, reminded: 14), isFalse);
      expect(due(since: 1, reminded: 13), isTrue);
    });

    test('a fresh backup silences an old reminder', () {
      expect(due(since: 19, reminded: 1), isFalse);
    });
  });

  test('D-07 parameters are checked', () {
    expect(
      reminderParamsFromJson({'evening_minute': 0, 'backup_after_days': 1}),
      (eveningMinute: 0, backupAfterDays: 1),
    );
    for (final bad in <Map<String, dynamic>>[
      {'evening_minute': 1440, 'backup_after_days': 7},
      {'evening_minute': 1080, 'backup_after_days': 0},
      {'backup_after_days': 7},
    ]) {
      expect(() => reminderParamsFromJson(bad), throwsFormatException);
    }
  });
}
