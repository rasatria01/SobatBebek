/// Injectable time source. Timestamps are UTC; daily rows use the local date.
abstract interface class Clock {
  DateTime nowUtc();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.timestamp();
}

// Asia/Jakarta is a fixed UTC+7 with no daylight saving, so no tz database.
const _jakartaOffset = Duration(hours: 7);

/// The Asia/Jakarta calendar date of [instant], as midnight UTC of that date
/// (a date label, not a moment), so day arithmetic stays exact.
DateTime jakartaDate(DateTime instant) {
  final wall = instant.toUtc().add(_jakartaOffset);
  return DateTime.utc(wall.year, wall.month, wall.day);
}

/// The moment the Jakarta [date] (as [jakartaDate] gives it) begins.
DateTime jakartaInstant(DateTime date) => date.subtract(_jakartaOffset);

/// The US Pacific calendar date of [instant], as a date label: the model's daily
/// quota resets at midnight there. Daylight saving runs from the second Sunday
/// of March (10:00 UTC) to the first Sunday of November (09:00 UTC).
DateTime pacificDate(DateTime instant) {
  final utc = instant.toUtc();
  final from = _sunday(utc.year, 3, 2).add(const Duration(hours: 10));
  final to = _sunday(utc.year, 11, 1).add(const Duration(hours: 9));
  final summer = !utc.isBefore(from) && utc.isBefore(to);
  final wall = utc.subtract(Duration(hours: summer ? 7 : 8));
  return DateTime.utc(wall.year, wall.month, wall.day);
}

/// The [nth] Sunday of [month].
DateTime _sunday(int year, int month, int nth) {
  final first = DateTime.utc(year, month);
  return DateTime.utc(
    year,
    month,
    1 + (DateTime.sunday - first.weekday) % 7 + 7 * (nth - 1),
  );
}

extension LocalDate on Clock {
  DateTime today() => jakartaDate(nowUtc());
}
