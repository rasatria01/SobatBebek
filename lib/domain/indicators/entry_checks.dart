// P1 entry validation (P-01): warnings on one day's typed values. A warning
// never blocks a save; the farmer confirms it and the record is flagged.

/// The "entry" section of a decoded thresholds_v*.json.
class EntryParams {
  const EntryParams({required this.feedGMin, required this.feedGMax});

  factory EntryParams.fromJson(Map<String, dynamic> json) {
    if (json['entry']
        case {'feed_g_min': final num min, 'feed_g_max': final num max}
        when min > 0 && max > min) {
      return EntryParams(feedGMin: min.toDouble(), feedGMax: max.toDouble());
    }
    throw const FormatException('entry: needs 0 < feed_g_min < feed_g_max');
  }

  /// Sane band of feed, g per bird per day; both limits are inside it.
  final double feedGMin;
  final double feedGMax;
}

/// [code] is what daily_record.flags stores.
enum EntryWarning {
  eggsOverLive('eggs_over_live'),
  deathsOverLive('deaths_over_live'),
  cullsOverLive('culls_over_live'),
  feedOutOfBand('feed_out_of_band');

  const EntryWarning(this.code);

  final String code;
}

// A value on a limit by hand must not miss it by a rounding error.
const _eps = 1e-9;

/// Feed in g per bird; null without a feed value or birds.
double? feedGramsPerBird(double? feedKg, int liveStart) =>
    feedKg == null || liveStart <= 0 ? null : 1000 * feedKg / liveStart;

/// The warnings of one day. [liveStart] is the live count at the start of the
/// day. A null value is unobserved and never warns.
List<EntryWarning> checkDay({
  required int liveStart,
  required EntryParams params,
  int? eggsWhole,
  int? eggsCracked,
  double? feedKg,
  int? deaths,
  int? culls,
  int? added,
}) {
  final eggs = (eggsWhole ?? 0) + (eggsCracked ?? 0);
  final deathsOver = deaths != null && deaths > liveStart;
  final grams = feedGramsPerBird(feedKg, liveStart);
  return [
    if (eggs > liveStart) EntryWarning.eggsOverLive,
    if (deathsOver) EntryWarning.deathsOverLive,
    // Birds leaving beyond those present would be lost from the live count.
    if (!deathsOver &&
        culls != null &&
        culls + (deaths ?? 0) > liveStart + (added ?? 0))
      EntryWarning.cullsOverLive,
    if (grams != null &&
        (grams < params.feedGMin - _eps || grams > params.feedGMax + _eps))
      EntryWarning.feedOutOfBand,
  ];
}
