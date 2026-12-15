// O-03 weekly report (T4-03 · P1, M1): the figures of one week of a farm, from
// the farmer's records. Pure Dart. Null means not recorded, never 0, and
// nothing is filled in: a sum or a mean is made of the days that have the value.
import '../indicators/flock.dart';
import '../indicators/indicators.dart';
import '../orchestrator/status_advice.dart';
import '../record_types.dart';

/// A report covers this many days, the span of the 7-day indicators.
const reportDays = 7;

/// What one cohort brings to a report. [records] and [notes] may reach back
/// before the week: the week before it is read from them as well.
class ReportCohort {
  const ReportCohort({
    required this.name,
    required this.cohort,
    required this.records,
    this.notes = const {},
    this.cages = const [],
    this.status,
    this.advice,
    this.vetOpen = false,
  });

  final String name;
  final ({
    DateTime arrivalDate,
    int? ageAtArrivalWk,
    int startCount,
    DateTime? closedDate,
  })
  cohort;
  final List<DayInput> records;

  /// What the farmer wrote on a day.
  final Map<DateTime, String> notes;

  /// The kandang it lives in, by name.
  final List<String> cages;

  /// The status of the last day of the week, as stored.
  final CohortStatus? status;

  /// The sentence of the status card; null when there is none.
  final StatusAdvice? advice;

  /// An open case that sends to the vet.
  final bool vetOpen;
}

typedef WeekNote = ({DateTime date, String text});

class CohortWeek {
  const CohortWeek({
    required this.name,
    required this.cages,
    required this.birdsStart,
    required this.birdsEnd,
    required this.deaths,
    required this.eggs,
    required this.eggDays,
    required this.hdp7,
    required this.hdp7Before,
    required this.hdpAverage,
    required this.feedGPerBird,
    required this.status,
    required this.advice,
    required this.vetOpen,
    required this.notes,
    required this.closedOn,
  });

  final String name;
  final List<String> cages;

  /// Alive at the start of the first day of the week in its life.
  final int birdsStart;

  /// Alive after the last day of the week (or of its life).
  final int birdsEnd;

  /// Over the days that recorded them; null when none did.
  final int? deaths;

  /// Whole and cracked eggs, over the days that recorded both; null if none did.
  final int? eggs;
  final int eggDays;

  /// The pooled 7-day laying % of the last day (the figure of the table), and
  /// of a week before it. Not [hdpAverage]: that is a mean of daily figures.
  final double? hdp7;
  final double? hdp7Before;

  /// The mean of the daily laying % of the days that have one; it differs from
  /// [hdp7] when the flock size changed or days are missing.
  final double? hdpAverage;

  /// Grams a bird a day, over the days that recorded feed.
  final double? feedGPerBird;
  final CohortStatus? status;
  final StatusAdvice? advice;
  final bool vetOpen;
  final List<WeekNote> notes;

  /// The day the cohort was closed, when that fell in the week.
  final DateTime? closedOn;
}

class WeeklyReport {
  const WeeklyReport({
    required this.from,
    required this.to,
    required this.cohorts,
    required this.birdsStart,
    required this.birdsEnd,
    required this.deaths,
    required this.eggs,
    required this.hdp7,
    required this.hdp7Before,
    required this.partial,
  });

  /// The first and the last day, both included.
  final DateTime from;
  final DateTime to;
  final List<CohortWeek> cohorts;

  /// Sums over the cohorts that have the figure; null when none has it.
  final int? birdsStart;
  final int? birdsEnd;
  final int? deaths;
  final int? eggs;

  /// All eggs over all birds of the cohorts together, not a mean of means.
  /// [hdp7Before] pools the cohorts of this report, so it can differ from the
  /// total of the earlier week's own report (a cohort that closed since is
  /// not in this one).
  final double? hdp7;
  final double? hdp7Before;

  /// Some cohort lacks a figure the totals add up.
  final bool partial;

  bool get isEmpty => cohorts.isEmpty;
}

/// The first day of the week ending on [to].
DateTime weekStart(DateTime to) => to.subtract(const Duration(days: 6));

/// The report of the [reportDays] days ending on [to]. A cohort is in it if it
/// had birds on any of them: not one that came later or closed before.
WeeklyReport weeklyReport({
  required Iterable<ReportCohort> cohorts,
  required DateTime to,
  required IndicatorParams params,
}) {
  final from = weekStart(to);
  final before = to.subtract(const Duration(days: reportDays));
  final weeks = <CohortWeek>[];
  final flock = <FlockDay>[];
  for (final c in cohorts) {
    final closed = c.cohort.closedDate;
    if (c.cohort.arrivalDate.isAfter(to) ||
        (closed != null && closed.isBefore(from))) {
      continue;
    }
    final days = computeIndicators(
      cohort: c.cohort,
      records: c.records,
      through: to,
      params: params,
    );
    final byDate = {for (final d in days) d.date: d};
    final inWeek = [
      for (final d in days)
        if (!d.date.isBefore(from)) d,
    ];
    if (inWeek.isEmpty) continue;
    final records = {for (final r in c.records) r.date: r};
    final last = inWeek.last;
    final lastRecord = records[last.date];

    final deaths = [for (final d in inWeek) ?records[d.date]?.deaths];
    final eggs = [
      for (final d in inWeek)
        ?totalEggs(records[d.date]?.eggsWhole, records[d.date]?.eggsCracked),
    ];
    var feedKg = 0.0, feedBirds = 0;
    for (final d in inWeek) {
      if (records[d.date]?.feedKg case final kg? when d.liveStart > 0) {
        feedKg += kg;
        feedBirds += d.liveStart;
      }
    }
    final daily = [for (final d in inWeek) ?d.hdp];
    // The whole life: the window of each total picks its own days.
    for (final d in days) {
      final r = records[d.date];
      flock.add((
        date: d.date,
        liveStart: d.liveStart,
        eggsWhole: r?.eggsWhole,
        eggsCracked: r?.eggsCracked,
      ));
    }

    weeks.add(
      CohortWeek(
        name: c.name,
        cages: c.cages,
        birdsStart: inWeek.first.liveStart,
        birdsEnd: birdsAfterDay(
          last.liveStart,
          deaths: lastRecord?.deaths,
          culls: lastRecord?.culls,
          added: lastRecord?.added,
        ),
        deaths: deaths.isEmpty ? null : deaths.fold<int>(0, (a, b) => a + b),
        eggs: eggs.isEmpty ? null : eggs.fold<int>(0, (a, b) => a + b),
        eggDays: eggs.length,
        hdp7: last.hdp7,
        hdp7Before: byDate[before]?.hdp7,
        hdpAverage: daily.isEmpty
            ? null
            : daily.fold(0.0, (a, b) => a + b) / daily.length,
        feedGPerBird: feedBirds == 0 ? null : feedKg * 1000 / feedBirds,
        status: c.status,
        advice: c.advice,
        vetOpen: c.vetOpen,
        closedOn: closed != null && !closed.isAfter(to) ? closed : null,
        notes: [
          for (final d in inWeek)
            if (c.notes[d.date]?.trim() case final text? when text.isNotEmpty)
              (date: d.date, text: text),
        ],
      ),
    );
  }

  int? sum(Iterable<int?> values) {
    final known = values.nonNulls.toList();
    return known.isEmpty ? null : known.fold<int>(0, (a, b) => a + b);
  }

  return WeeklyReport(
    from: from,
    to: to,
    cohorts: weeks,
    birdsStart: sum(weeks.map((w) => w.birdsStart)),
    birdsEnd: sum(weeks.map((w) => w.birdsEnd)),
    deaths: sum(weeks.map((w) => w.deaths)),
    eggs: sum(weeks.map((w) => w.eggs)),
    hdp7: flockHdp(
      days: flock,
      through: to,
      params: params,
      windowDays: reportDays,
    ).hdp,
    hdp7Before: flockHdp(
      days: flock,
      through: before,
      params: params,
      windowDays: reportDays,
    ).hdp,
    partial: weeks.any((w) => w.deaths == null || w.eggs == null),
  );
}
