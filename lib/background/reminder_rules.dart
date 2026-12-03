// D-07 reminders: when to remind and when the daily job runs next. Pure; every
// date is an Asia/Jakarta date (see core/clock).
import '../core/clock.dart';

typedef ReminderParams = ({
  int eveningMinute, // default reminder time, minutes after midnight
  int backupAfterDays,
});

ReminderParams reminderParamsFromJson(Map<String, dynamic> json) {
  if (json
      case {
        'evening_minute': final int minute,
        'backup_after_days': final int days,
      }
      when minute >= 0 && minute < Duration.minutesPerDay && days > 0) {
    return (eveningMinute: minute, backupAfterDays: days);
  }
  throw const FormatException('reminders: bad evening_minute or days');
}

/// The moment of [minute] (after midnight) on the Jakarta date [date].
DateTime _at(DateTime date, int minute) =>
    jakartaInstant(date).add(Duration(minutes: minute));

/// When the daily job runs next: the first reminder time more than a minute
/// away, so a run never asks for itself again.
DateTime nextRun(DateTime now, int minute) {
  final earliest = now.add(const Duration(minutes: 1));
  final today = _at(jakartaDate(now), minute);
  return today.isAfter(earliest) ? today : today.add(const Duration(days: 1));
}

/// How long to ask the phone to wait for [at]. workmanager drops the fraction
/// of a second, so the wait is rounded up: a run is never before [at].
Duration jobDelay(DateTime at, DateTime now) => Duration(
  seconds: (at.difference(now).inMicroseconds / Duration.microsecondsPerSecond)
      .ceil(),
);

/// Once a day, from the reminder time to midnight, while a cohort lacks today's
/// record. A run Android delays past midnight reminds of nothing.
bool eveningReminderDue({
  required DateTime now,
  required int minute,
  required bool anyLacking,
  required DateTime? lastReminded,
}) {
  final today = jakartaDate(now);
  return anyLacking &&
      lastReminded != today &&
      !now.isBefore(_at(today, minute));
}

/// [since] is the date of the last backup, or of the first setup if there was
/// none. Repeats after the same number of days until a backup is made. Like the
/// evening reminder, only from the reminder time to midnight.
bool backupReminderDue({
  required DateTime now,
  required int minute,
  required DateTime since,
  required DateTime? lastReminded,
  required int afterDays,
}) {
  final today = jakartaDate(now);
  bool old(DateTime date) => today.difference(date).inDays >= afterDays;
  return !now.isBefore(_at(today, minute)) &&
      old(since) &&
      (lastReminded == null || old(lastReminded));
}
