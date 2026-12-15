// P1 indicators (P-02, P-03): per cohort per calendar day, from daily records.
// NULL means unobserved, never 0; a formula missing a value it needs is null.

/// Dates are date labels (midnight UTC, see core/clock.dart). [closedDate] is
/// the last day the cohort exists, null while it is open.
typedef CohortInput = ({
  DateTime arrivalDate,
  int? ageAtArrivalWk,
  int startCount,
  DateTime? closedDate,
});

/// One daily record.
typedef DayInput = ({
  DateTime date,
  int? eggsWhole,
  int? eggsCracked,
  double? feedKg,
  int? deaths,
  int? culls,
  int? added,
});

typedef DayIndicators = ({
  DateTime date,
  int liveStart, // birds at the start of the day
  double? hdp, // % of live birds
  double? hdp7, // %
  double? dHdp7, // points against 7 days earlier
  double? crackPct7, // % of all eggs
  double? feedG, // g per bird, this day
  double? mort7, // fraction of the birds alive at the window start
  int? ageWk, // completed weeks
});

class IndicatorParams {
  const IndicatorParams({required this.minObservedDays});

  /// Reads the "indicators" section of a decoded thresholds_v*.json.
  factory IndicatorParams.fromJson(Map<String, dynamic> json) {
    final section = json['indicators'];
    final min = section is Map ? section['min_observed_days'] : null;
    if (min is! int || min < 1 || min > _window) {
      throw const FormatException('indicators.min_observed_days must be 1..7');
    }
    return IndicatorParams(minObservedDays: min);
  }

  /// Observed days a 7-day indicator needs.
  final int minObservedDays;
}

// Part of the metric definitions (HDP7, 7-day mortality), so not a parameter.
const _window = 7;

/// One entry per calendar day from arrival to [through], or to the closing day
/// if that comes first. Days without a record still get an entry. Records
/// outside that range are ignored.
///
/// The live count is a ledger of recorded movements: a missing day or a NULL
/// deaths, culls or added moves no birds. It never goes below zero.
List<DayIndicators> computeIndicators({
  required CohortInput cohort,
  required Iterable<DayInput> records,
  required DateTime through,
  required IndicatorParams params,
}) {
  final arrival = _label(cohort.arrivalDate);
  var last = _label(through);
  final closed = cohort.closedDate;
  if (closed != null && _label(closed).isBefore(last)) last = closed;

  final byDate = <DateTime, DayInput>{};
  for (final r in records) {
    if (byDate.containsKey(_label(r.date))) {
      throw ArgumentError.value(r.date, 'records', 'two records for one day');
    }
    byDate[r.date] = r;
  }

  final days = <DayInput?>[]; // by day since arrival
  final result = <DayIndicators>[];
  var live = cohort.startCount;
  for (
    var date = arrival;
    !date.isAfter(last);
    date = date.add(const Duration(days: 1))
  ) {
    final i = result.length;
    final record = byDate[date];
    days.add(record);
    final from = i < _window ? 0 : i - _window + 1;

    // Eggs and birds summed over the days where HDP is defined.
    var observed = 0, eggs = 0, cracked = 0, birds = 0;
    // Deaths summed over the days that recorded them; gaps are not scaled up.
    var deathDays = 0, deaths = 0;
    for (var j = from; j <= i; j++) {
      final r = days[j];
      if (r == null) continue;
      final liveThen = j == i ? live : result[j].liveStart;
      final total = _eggs(r);
      if (total != null && liveThen > 0) {
        observed++;
        eggs += total;
        cracked += r.eggsCracked!;
        birds += liveThen;
      }
      if (r.deaths case final d?) {
        deathDays++;
        deaths += d;
      }
    }
    final enough = observed >= params.minObservedDays;
    final hdp7 = enough ? eggs / birds * 100 : null;
    final weekAgo = i >= _window ? result[i - _window].hdp7 : null;
    // Mortality needs the whole window inside the cohort's life.
    final startBirds = i < _window - 1 ? 0 : result[from].liveStart;

    final feed = record?.feedKg;
    final age = cohort.ageAtArrivalWk;
    result.add((
      date: date,
      liveStart: live,
      hdp: layingPercent(
        eggsWhole: record?.eggsWhole,
        eggsCracked: record?.eggsCracked,
        live: live,
      ),
      hdp7: hdp7,
      dHdp7: hdp7 != null && weekAgo != null ? hdp7 - weekAgo : null,
      crackPct7: enough && eggs > 0 ? cracked / eggs * 100 : null,
      feedG: feed != null && live > 0 ? 1000 * feed / live : null,
      mort7: startBirds > 0 && deathDays >= params.minObservedDays
          ? deaths / startBirds
          : null,
      ageWk: age == null ? null : age + i ~/ _window,
    ));

    if (record != null) {
      live = birdsAfterDay(
        live,
        deaths: record.deaths,
        culls: record.culls,
        added: record.added,
      );
    }
  }
  return result;
}

/// All eggs of the day; null unless both counts were observed.
int? _eggs(DayInput r) => totalEggs(r.eggsWhole, r.eggsCracked);

/// Whole and cracked eggs together; null unless both counts were observed.
int? totalEggs(int? whole, int? cracked) =>
    whole == null || cracked == null ? null : whole + cracked;

/// HDP of one day: eggs as a % of the [live] birds at the start of the day.
/// Null without both egg counts or without birds; a missing count is never 0.
double? layingPercent({
  required int? eggsWhole,
  required int? eggsCracked,
  required int live,
}) {
  final total = totalEggs(eggsWhole, eggsCracked);
  return total == null || live <= 0 ? null : total / live * 100;
}

/// The birds alive after a day: the ledger step of [computeIndicators]. A null
/// movement moves no birds; the count never goes below zero.
int birdsAfterDay(int liveStart, {int? deaths, int? culls, int? added}) {
  final left = liveStart + (added ?? 0) - (deaths ?? 0) - (culls ?? 0);
  return left < 0 ? 0 : left;
}

DateTime _label(DateTime d) {
  if (d != DateTime.utc(d.year, d.month, d.day)) {
    throw ArgumentError.value(d, 'date', 'not a date label (midnight UTC)');
  }
  return d;
}
