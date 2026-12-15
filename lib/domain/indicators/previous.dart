// P1 indicators (D-6): the figure a status card sets beside the current one.
// Pure Dart.

/// The 7-day laying % (hdp7) as it stood on the recorded day before
/// [lastRecord], the latest day the farmer logged. [recorded] are the days with
/// a record; [hdp7] holds the stored value of each day.
///
/// Null when there is no earlier recorded day or that day has no value: nothing
/// is filled in from a neighbouring day.
double? previousHdp7({
  required DateTime lastRecord,
  required Iterable<DateTime> recorded,
  required Iterable<({DateTime date, double? hdp7})> hdp7,
}) {
  DateTime? before;
  for (final d in recorded) {
    if (d.isBefore(lastRecord) && (before == null || d.isAfter(before))) {
      before = d;
    }
  }
  if (before == null) return null;
  for (final day in hdp7) {
    if (day.date == before) return day.hdp7;
  }
  return null;
}
