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

extension LocalDate on Clock {
  DateTime today() => jakartaDate(nowUtc());
}
