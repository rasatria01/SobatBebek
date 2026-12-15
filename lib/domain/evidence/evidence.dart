// P1 evidence (P-04): discretises indicators, weather and events of one cohort
// on one day into abnormal (1), normal (0) or unobserved (null).
// A missing input never gives 0.

import '../curve/status.dart';
import '../indicators/indicators.dart';
import '../photo/photo_signs.dart';
import '../record_types.dart';
import 'extraction.dart';
import 'params.dart';

/// One evidence variable. [abnormal] is true (1), false (0) or null
/// (unobserved). [inputs] are the values that set it, JSON-encodable; a null
/// among them is an input that was missing.
typedef Evidence = ({bool? abnormal, Map<String, Object?> inputs});

typedef EvidenceSet = ({
  Evidence e1, // sudden drop
  Evidence e2, // below target
  Evidence e3, // high cracks
  Evidence e4, // feed intake off
  Evidence e5, // mortality up
  Evidence e6, // weather stress
  Evidence e7, // symptoms reported
  Evidence e8, // visual sign: from photos (M3)
  Evidence e9, // feed changed suddenly
});

typedef WeatherInput = ({DateTime date, double? tMax, double? rainMm});

typedef EventInput = ({DateTime date, EventType type});

const Evidence unobservedEvidence = (abnormal: null, inputs: {});

// Same reason as in curve/status.dart: a value on a limit by hand must not miss
// it by a rounding error.
const _eps = 1e-9;

/// Evidence of one cohort on [date].
///
/// [days] and [statuses] are the whole outputs of computeIndicators and
/// computeStatus for the cohort. [farmCohorts] holds the indicators of every
/// cohort of the farm, this one and closed ones included. [events] are the
/// cohort's own and the farm-wide events. [weather] has at most one entry per
/// day; null when there is none at all. [farmerSaysSuddenChange] is the
/// farmer's answer about a sudden feed change, null when not asked.
/// [symptoms] are those the farmer reported (M-03); none is not "no symptoms".
/// [visual] are the signs a photo showed with the confidence E8 needs (M3);
/// none is not "nothing to see".
///
/// Records after [date] are ignored. Outside the cohort's life the evidence
/// from records is unobserved.
EvidenceSet computeEvidence({
  required DateTime date,
  required List<DayIndicators> days,
  required List<DayStatus> statuses,
  required Iterable<List<DayIndicators>> farmCohorts,
  required Iterable<EventInput> events,
  required EvidenceParams params,
  Iterable<WeatherInput>? weather,
  bool? farmerSaysSuddenChange,
  Set<Symptom> symptoms = const {},
  List<SeenSign> visual = const [],
}) {
  _checkLabel(date);
  if (statuses.length != days.length) {
    throw ArgumentError.value(statuses.length, 'statuses', 'not one per day');
  }
  final i = _indexOf(days, date);
  return (
    e1: _suddenDrop(i == null ? null : days[i], statuses, i, params),
    e2: _belowTarget(days, statuses, i, params),
    e3: _highCracks(days, i, params),
    e4: _feedOff(days, i, params),
    e5: _mortalityUp(date, days, i, farmCohorts, params),
    e6: _weatherStress(date, weather, params),
    e7: _symptomsReported(symptoms),
    e8: _visualSigns(visual),
    e9: _feedChanged(date, events, farmerSaysSuddenChange, params),
  );
}

/// E8: at least one sign of a photo with confidence of the minimum or more. The
/// inputs name the signs and how sure the model was, never the photo.
Evidence _visualSigns(List<SeenSign> visual) => visual.isEmpty
    ? unobservedEvidence
    : (
        abnormal: true,
        inputs: {
          'signs': [
            for (final s in [
              ...visual,
            ]..sort((a, b) => a.code.compareTo(b.code)))
              {
                'code': s.code,
                'confidence': (s.confidence * 100).round() / 100,
              },
          ],
        },
      );

/// E7: at least one sign reported.
Evidence _symptomsReported(Set<Symptom> symptoms) => symptoms.isEmpty
    ? unobservedEvidence
    : (
        abnormal: true,
        inputs: {
          'symptoms': [
            for (final s in Symptom.values)
              if (symptoms.contains(s)) s.code,
          ],
        },
      );

/// E1: ΔHDP7 <= -3, or status turun. Normal needs both known: with either one
/// missing, the other being fine does not rule the drop out.
Evidence _suddenDrop(
  DayIndicators? day,
  List<DayStatus> statuses,
  int? i,
  EvidenceParams params,
) {
  final drop = day?.dHdp7;
  final status = i == null ? null : statuses[i].status;
  final met =
      status == CohortStatus.turun ||
      (drop != null && drop <= params.dropDHdp7AtMost + _eps);
  return (
    abnormal: met
        ? true
        : drop == null || status == null
        ? null
        : false,
    inputs: {'d_hdp7': drop, 'status': status?.code},
  );
}

/// E2: mean of HDP7 - T(age) over the last 14 days <= -5. The mean is taken
/// over the days that have both; fewer than the minimum gives unobserved.
Evidence _belowTarget(
  List<DayIndicators> days,
  List<DayStatus> statuses,
  int? i,
  EvidenceParams params,
) {
  final gaps = <double>[
    if (i != null)
      for (var j = i; j >= 0 && j > i - params.targetWindowDays; j--)
        if ((days[j].hdp7, statuses[j].target) case (
          final hdp7?,
          final target?,
        ))
          hdp7 - target,
  ];
  final mean = gaps.length < params.targetMinDays
      ? null
      : gaps.reduce((a, b) => a + b) / gaps.length;
  return (
    abnormal: mean == null ? null : mean <= params.targetMeanGapAtMost + _eps,
    inputs: {'mean_gap': mean, 'gap_days': gaps.length},
  );
}

/// E3: 7-day crack % at least 2 points above the cohort's median of the same
/// figure over the 8 weeks before the current 7 days, so the two never share a
/// record.
Evidence _highCracks(List<DayIndicators> days, int? i, EvidenceParams params) {
  final now = i == null ? null : days[i].crackPct7;
  final history = <double>[
    if (i != null)
      for (var ago = 7; ago < 7 + params.crackBaselineDays && ago <= i; ago++)
        ?days[i - ago].crackPct7,
  ];
  final median = history.length < params.crackMinBaselineDays
      ? null
      : _median(history);
  return (
    abnormal: now == null || median == null
        ? null
        : now - median >= params.crackPointsAbove - _eps,
    inputs: {
      'crack_pct7': now,
      'median': median,
      'median_days': history.length,
    },
  );
}

/// Whether the farmer's count of cracked eggs for [date] would turn an
/// unobserved E3 into an observed one (K-02 asks only then): that day has its
/// whole eggs recorded but not the cracked ones, and with them both the 7-day
/// figure and its baseline exist. [records] are the cohort's daily records.
bool crackCountWouldDecideE3({
  required CohortInput cohort,
  required Iterable<DayInput> records,
  required DateTime date,
  required IndicatorParams indicatorParams,
  required EvidenceParams params,
}) {
  var open = false;
  final answered = [
    for (final r in records)
      if (r.date == date && r.eggsWhole != null && r.eggsCracked == null)
        () {
          open = true;
          return (
            date: r.date,
            eggsWhole: r.eggsWhole,
            eggsCracked: 0, // any count: only whether E3 exists matters
            feedKg: r.feedKg,
            deaths: r.deaths,
            culls: r.culls,
            added: r.added,
          );
        }()
      else
        r,
  ];
  if (!open) return false;
  final days = computeIndicators(
    cohort: cohort,
    records: answered,
    through: date,
    params: indicatorParams,
  );
  return _highCracks(days, _indexOf(days, date), params).abnormal != null;
}

/// E4: the day's feed g/bird more than 10% above or below the cohort's median
/// over the 4 weeks before that day. A median of 0 cannot be judged against.
Evidence _feedOff(List<DayIndicators> days, int? i, EvidenceParams params) {
  final now = i == null ? null : days[i].feedG;
  final history = <double>[
    if (i != null)
      for (var ago = 1; ago <= params.feedBaselineDays && ago <= i; ago++)
        ?days[i - ago].feedG,
  ];
  final median = history.length < params.feedMinBaselineDays
      ? null
      : _median(history);
  return (
    abnormal: now == null || median == null || median <= 0
        ? null
        : (now - median).abs() > params.feedFractionAbove * median + _eps,
    inputs: {'feed_g': now, 'median': median, 'median_days': history.length},
  );
}

/// E5: 7-day mortality (a fraction) at least twice the farm's rate.
///
/// The farm rate is also a 7-day fraction: deaths over birds, pooled over every
/// cohort's 7-day windows in the 8 weeks before the current one. It needs data
/// in at least the minimum number of those weeks. Fewer deaths than the minimum
/// is never abnormal; that also settles a farm rate of 0, where "twice" would
/// otherwise hold for no deaths at all.
Evidence _mortalityUp(
  DateTime date,
  List<DayIndicators> days,
  int? i,
  Iterable<List<DayIndicators>> farmCohorts,
  EvidenceParams params,
) {
  final now = i == null ? null : days[i].mort7;
  // mort7 exists only with a whole window, so i - 6 is in range.
  final deaths = now == null ? null : (now * days[i! - 6].liveStart).round();

  var farmDeaths = 0.0, farmBirds = 0;
  final weeks = <int>{};
  for (final cohort in farmCohorts) {
    for (var week = 1; week <= params.mortBaselineWeeks; week++) {
      final j = _indexOf(cohort, date.subtract(Duration(days: 7 * week)));
      if (j == null) continue;
      final mort = cohort[j].mort7;
      if (mort == null) continue;
      final birds = cohort[j - 6].liveStart;
      farmDeaths += mort * birds;
      farmBirds += birds;
      weeks.add(week);
    }
  }
  final rate = weeks.length < params.mortMinBaselineWeeks
      ? null
      : farmDeaths / farmBirds;
  return (
    abnormal: now == null || rate == null
        ? null
        : deaths! >= params.mortMinDeaths &&
              now >= params.mortTimesFarmRate * rate - _eps,
    inputs: {
      'mort7': now,
      'deaths7': deaths,
      'farm_rate7': rate,
      'farm_weeks': weeks.length,
    },
  );
}

/// E6: max temperature >= 33 C on 2 of the last 5 days, or heavy rain on any of
/// the last 3. The day itself is the last of them.
///
/// With days missing: abnormal as soon as the observed days meet either part;
/// normal only if neither part could be met whatever the missing days held;
/// otherwise unobserved.
Evidence _weatherStress(
  DateTime date,
  Iterable<WeatherInput>? weather,
  EvidenceParams params,
) {
  final byDate = <DateTime, WeatherInput>{};
  for (final w in weather ?? const <WeatherInput>[]) {
    _checkLabel(w.date);
    if (byDate.containsKey(w.date)) {
      throw ArgumentError.value(w.date, 'weather', 'two entries for one day');
    }
    byDate[w.date] = w;
  }
  WeatherInput? ago(int n) => byDate[date.subtract(Duration(days: n))];

  final temps = <double>[
    for (var n = 0; n < params.heatWindowDays; n++) ?ago(n)?.tMax,
  ];
  final rains = <double>[
    for (var n = 0; n < params.rainWindowDays; n++) ?ago(n)?.rainMm,
  ];
  final hot = temps.where((t) => t >= params.heatTMax - _eps).length;
  final heavy = rains.where((r) => r >= params.heavyRainMm - _eps).length;
  final met = hot >= params.heatDays || heavy > 0;
  final ruledOut =
      hot + (params.heatWindowDays - temps.length) < params.heatDays &&
      rains.length == params.rainWindowDays;
  return (
    abnormal: met
        ? true
        : ruledOut
        ? false
        : null,
    inputs: {
      'hot_days': hot,
      'temp_days': temps.length,
      'heavy_rain_days': heavy,
      'rain_days': rains.length,
    },
  );
}

/// E9: a sudden feed change in the last 14 days, recorded or told by the
/// farmer. Normal needs something that speaks about it: the farmer saying no,
/// or a gradual change recorded in the window. An empty event log is
/// unobserved, since an unrecorded change looks the same as none.
Evidence _feedChanged(
  DateTime date,
  Iterable<EventInput> events,
  bool? farmerSays,
  EvidenceParams params,
) {
  final from = date.subtract(Duration(days: params.feedChangeWindowDays - 1));
  DateTime? sudden, gradual; // the latest of each in the window
  for (final e in events) {
    _checkLabel(e.date);
    if (e.date.isBefore(from) || e.date.isAfter(date)) continue;
    if (e.type == EventType.feedChangeSudden) {
      if (sudden == null || e.date.isAfter(sudden)) sudden = e.date;
    } else if (e.type == EventType.feedChangeGradual) {
      if (gradual == null || e.date.isAfter(gradual)) gradual = e.date;
    }
  }
  return (
    abnormal: sudden != null || farmerSays == true
        ? true
        : farmerSays == false || gradual != null
        ? false
        : null,
    inputs: {
      'sudden_change_on': sudden?.toIso8601String().substring(0, 10),
      'gradual_change_on': gradual?.toIso8601String().substring(0, 10),
      'farmer_says_sudden': farmerSays,
    },
  );
}

/// Position of [date] in the output of computeIndicators, which has one entry
/// per calendar day; null outside it.
int? _indexOf(List<DayIndicators> days, DateTime date) {
  if (days.isEmpty) return null;
  final i = date.difference(days.first.date).inDays;
  return i < 0 || i >= days.length ? null : i;
}

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

void _checkLabel(DateTime d) {
  if (d != DateTime.utc(d.year, d.month, d.day)) {
    throw ArgumentError.value(d, 'date', 'not a date label (midnight UTC)');
  }
}
