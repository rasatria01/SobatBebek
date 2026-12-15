// P1 indicators (D-6): the figure a status card sets beside the current one.
// Pure Dart.

/// The 7-day laying % (hdp7) from exactly one week before [asOf], the day the
/// card's own figure is for. It is the same value the indicator takes as
/// `weekAgo` for dHdp7, so the figure on the card minus this one is the drop
/// shown. [hdp7] holds the stored value of each day.
///
/// Null when that day is not there or has no value: nothing is filled in from
/// a neighbouring day.
double? previousHdp7({
  required DateTime asOf,
  required Iterable<({DateTime date, double? hdp7})> hdp7,
}) {
  final weekBefore = asOf.isUtc
      ? DateTime.utc(asOf.year, asOf.month, asOf.day - 7)
      : DateTime(asOf.year, asOf.month, asOf.day - 7);
  for (final day in hdp7) {
    if (day.date == weekBefore) return day.hdp7;
  }
  return null;
}
