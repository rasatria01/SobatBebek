// O-03 weekly report (T4-03 · P1, M1): the figures of a week from records.
// Invented numbers only; no drug or dose anywhere.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/report/weekly_report.dart';

const params = IndicatorParams(minObservedDays: 5);
final to = DateTime.utc(2026, 3, 31);
DateTime day(int back) => to.subtract(Duration(days: back));

DayInput record(
  DateTime date, {
  int? whole,
  int? cracked,
  double? feed,
  int? deaths,
  int? culls,
  int? added,
}) => (
  date: date,
  eggsWhole: whole,
  eggsCracked: cracked,
  feedKg: feed,
  deaths: deaths,
  culls: culls,
  added: added,
);

ReportCohort cohort(
  String name, {
  required DateTime arrival,
  int start = 100,
  DateTime? closed,
  List<DayInput> records = const [],
  Map<DateTime, String> notes = const {},
}) => ReportCohort(
  name: name,
  cohort: (
    arrivalDate: arrival,
    ageAtArrivalWk: 30,
    startCount: start,
    closedDate: closed,
  ),
  records: records,
  notes: notes,
);

WeeklyReport report(Iterable<ReportCohort> cohorts) =>
    weeklyReport(cohorts: cohorts, to: to, params: params);

void main() {
  test('O-03 a week of 7 days, its figures and the week before', () {
    // 100 birds from 20 days back. Last week 50 eggs a day, this week 60,
    // except two days without a record and one without feed.
    final records = [
      for (var back = 19; back >= 0; back--)
        if (back != 3 && back != 1)
          record(
            day(back),
            whole: back > 6 ? 49 : 59,
            cracked: 1,
            feed: back == 5 ? null : 12,
            deaths: back == 2 ? 3 : 0,
            culls: back == 0 ? 1 : null,
          ),
    ];
    final w = report([
      cohort(
        'Kandang A',
        arrival: day(20),
        records: records,
        notes: {day(2): '  Pakan baru datang  ', day(10): 'minggu lalu'},
      ),
    ]);
    expect((w.from, w.to), (day(6), day(0)));
    final c = w.cohorts.single;
    expect(c.birdsStart, 100);
    expect(c.birdsEnd, 96); // 3 died on day 2, 1 left on day 0
    expect(c.deaths, 3);
    expect((c.eggs, c.eggDays), (5 * 60, 5)); // two days have no record
    // Observed on 5 days, with 100, 100, 100, 100 and 97 birds alive.
    expect(c.hdp7, closeTo(300 / 497 * 100, 1e-9));
    expect(c.hdp7Before, closeTo(50, 1e-9));
    expect(c.hdpAverage, closeTo((4 * 60 + 6000 / 97) / 5, 1e-9));
    // 12 kg on the 4 days with feed, 397 birds fed over them.
    expect(c.feedGPerBird, closeTo(48000 / 397, 1e-9));
    expect(c.notes.map((n) => n.text), ['Pakan baru datang']); // this week only
  });

  test('O-03 no record in the week: every figure is null, never 0', () {
    final w = report([
      cohort(
        'Kandang A',
        arrival: day(30),
        records: [for (var b = 20; b > 7; b--) record(day(b), whole: 50)],
      ),
    ]);
    final c = w.cohorts.single;
    expect(
      [c.deaths, c.eggs, c.hdp7, c.hdpAverage, c.feedGPerBird],
      [null, null, null, null, null],
    );
    // Birds are a ledger of what was recorded, so a quiet week keeps them.
    expect((c.birdsStart, c.birdsEnd), (100, 100));
    expect([w.deaths, w.eggs, w.hdp7], [null, null, null]);
  });

  test('O-03 fewer observed days than needed: no 7-day figure', () {
    final w = report([
      cohort(
        'A',
        arrival: day(30),
        records: [
          for (var b = 3; b >= 0; b--) record(day(b), whole: 50, cracked: 0),
        ],
      ),
    ]);
    expect(w.cohorts.single.hdp7, isNull);
    expect(w.cohorts.single.eggs, 200); // a sum needs no minimum
  });

  test('O-03 a cohort is in the week only while it has birds', () {
    final w = report([
      cohort('later', arrival: day(0).add(const Duration(days: 1))),
      cohort('gone', arrival: day(40), closed: day(7)),
      cohort('closing', arrival: day(40), closed: day(6)),
      cohort('arriving', arrival: day(2)),
    ]);
    expect([for (final c in w.cohorts) c.name], ['closing', 'arriving']);
    // Arrived on day 2: its first day in the week is its first day.
    expect(w.cohorts.last.birdsStart, 100);
  });

  test('O-03 the total pools eggs and birds, it is no mean of means', () {
    List<DayInput> days(int whole, {int deaths = 0}) => [
      for (var b = 20; b >= 0; b--)
        record(day(b), whole: whole, cracked: 0, deaths: deaths),
    ];
    // 80% of 100 birds and 30% of 300: 170 of 400 is 42.5, the mean is 55.
    final w = report([
      cohort('small', arrival: day(20), start: 100, records: days(80)),
      cohort('big', arrival: day(20), start: 300, records: days(90)),
    ]);
    expect(w.hdp7, closeTo(42.5, 1e-9));
    expect((w.birdsStart, w.eggs), (400, 7 * 170));
    expect(w.partial, isFalse);
    final lacking = report([
      cohort('a', arrival: day(20), records: days(80)),
      cohort('b', arrival: day(20)),
    ]);
    expect(lacking.partial, isTrue);
    expect(lacking.eggs, 7 * 80); // the cohort without records adds nothing
  });

  test('O-03 a farm without cohorts has an empty report', () {
    final w = report(const []);
    expect(w.isEmpty, isTrue);
    expect([w.birdsStart, w.deaths, w.eggs, w.hdp7], [null, null, null, null]);
  });

  test('O-03 status words come from the stored status only', () {
    final w = report([
      ReportCohort(
        name: 'A',
        cohort: (
          arrivalDate: day(20),
          ageAtArrivalWk: 30,
          startCount: 10,
          closedDate: null,
        ),
        records: const [],
        status: CohortStatus.waspada,
        vetOpen: true,
      ),
    ]);
    expect(
      (w.cohorts.single.status, w.cohorts.single.vetOpen),
      (CohortStatus.waspada, true),
    );
  });

  test('O-03 a closing after the week is not shown as closed in it', () {
    final w = report([
      cohort(
        'later',
        arrival: day(20),
        closed: to.add(const Duration(days: 2)),
      ),
      cohort('in', arrival: day(20), closed: day(1)),
    ]);
    expect([for (final c in w.cohorts) c.closedOn], [null, day(1)]);
  });
}
