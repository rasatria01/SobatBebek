// M1 curves, calibration and EWMA status: hand-computed fixtures (M-01, M-02).

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/curve/calibration.dart';
import 'package:sobat_bebek/domain/curve/curve.dart';
import 'package:sobat_bebek/domain/curve/status.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/record_types.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

// lambda 0.3, z0 0, a 3, b 6, drop -5, window 14
final _params = CurveParams.fromJson(_json('assets/params/thresholds_v1.json'));

/// Test curve, not a breed: (age in weeks, HDP %).
BreedCurve _curve(List<(int, num)> points) => BreedCurve.fromJson({
  'id': 'test',
  'name': 'test',
  'source': 'fixture',
  'placeholder': true,
  'points': [
    for (final (age, hdp) in points) {'age_wk': age, 'hdp': hdp},
  ],
});

/// Day n, counted from 0 = 1 January 2026.
DateTime _d(int n) => DateTime.utc(2026, 1, 1 + n);

DayIndicators _day(int n, {double? hdp7, double? dHdp7, int? age = 40}) => (
  date: _d(n),
  liveStart: 100,
  hdp: null,
  hdp7: hdp7,
  dHdp7: dHdp7,
  crackPct7: null,
  feedG: null,
  mort7: null,
  ageWk: age,
);

Matcher _is(double v) => closeTo(v, 1e-9);

// Flat T = 70 with k = 0.9 gives B = 63.
final _flat = _curve([(18, 70), (80, 70)]);

List<DayStatus> _status(List<DayIndicators> days, {double? k = 0.9}) =>
    computeStatus(days: days, curve: _flat, k: k, params: _params);

// Ten weeks, arrival at 20 weeks of age, so week w has age 20 + w.
final _weekCurve = _curve([
  (20, 50),
  (22, 50),
  (23, 30),
  (24, 40),
  (25, 50),
  (29, 50),
]);

/// Week w ends on day 7w + 6; its HDP7 is read there. Other days carry 99 to
/// show they are not used.
List<DayIndicators> _weeks(
  List<double?> weekly, {
  Map<int, double> dHdp7 = const {},
}) => [
  for (var n = 0; n < weekly.length * 7; n++)
    _day(
      n,
      hdp7: n % 7 == 6 ? weekly[n ~/ 7] : 99,
      dHdp7: dHdp7[n],
      age: 20 + n ~/ 7,
    ),
];

const _weekly = <double?>[10, 10, 10, 24, 38, null, 45, 10, 10, 10];

CalibrationReport _calibrate(
  List<DayIndicators> days, {
  List<int> events = const [],
  List<int> alerts = const [],
}) => calibrateCohort(
  days: days,
  curve: _weekCurve,
  eventDates: events.map(_d),
  alertDates: alerts.map(_d),
  params: _params,
);

void main() {
  group('M1 target curve', () {
    test('M1 interpolates between points and does not extrapolate', () {
      final c = _curve([(20, 10), (30, 70), (40, 50)]);
      expect(c.targetAt(20), _is(10));
      expect(c.targetAt(25), _is(40)); // 10 + 60 * 5/10
      expect(c.targetAt(30), _is(70));
      expect(c.targetAt(35), _is(60)); // 70 - 20 * 5/10
      expect(c.targetAt(40), _is(50));
      expect(c.targetAt(19), isNull);
      expect(c.targetAt(41), isNull);
      expect(c.targetAt(null), isNull);
    });

    test('M1 shipped curves load and are marked as placeholder', () {
      final json = _json('assets/params/curves_v1.json');
      final curves = breedCurvesFromJson(json);
      expect(curves.values.every((c) => c.isPlaceholder), isTrue);
      expect(curves['placeholder']!.source, startsWith('PLACEHOLDER'));
      expect(json['note'], startsWith('PLACEHOLDER'));
    });

    test(
      'M1 shipped provisional curve gives a baseline and says it is one',
      () {
        final curve = breedCurvesFromJson(
          _json('assets/params/curves_v2.json'),
        )['umum']!;
        expect(curve.isPlaceholder, isFalse);
        expect(curve.source, startsWith('ESTIMATE'));
        expect(curve.name, contains('perkiraan'));
        // First year of lay, weeks 25..76, averages about 61 %.
        final year = [for (var w = 25; w < 77; w++) curve.targetAt(w)!];
        expect(year.reduce((a, b) => a + b) / year.length, closeTo(61, 1));
        expect(curve.targetAt(41), 80);
      },
    );

    test('M1 rejects malformed curves and parameters', () {
      expect(() => _curve([(20, 10)]), throwsFormatException);
      expect(() => _curve([(20, 10), (20, 20)]), throwsFormatException);
      expect(() => _curve([(20, 10), (30, 101)]), throwsFormatException);
      expect(() => breedCurvesFromJson({}), throwsFormatException);
      final ok = _json('assets/params/thresholds_v1.json')['curve'] as Map;
      for (final bad in <Map<String, Object>>[
        {'ewma_lambda': 0},
        {'ewma_lambda': 1.1},
        {'turun_points': 3}, // not above a
        {'turun_d_hdp7_below': 5},
        {'clean_window_days': -1},
      ]) {
        expect(
          () => CurveParams.fromJson({
            'curve': {...ok, ...bad},
          }),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
  });

  group('M1 calibration', () {
    // Events on day 0 and day 63, window 14:
    //   weeks 0..2 start on day 0, 7, 14, within 14 days after day 0
    //   week 3 starts on day 21: clean
    //   week 6 ends on day 48, 15 days before day 63: clean
    //   week 7 ends on day 55, 8 days before; weeks 8, 9 as well
    // Week 5 has no HDP7. Used weeks (HDP7, T): (24, 30) (38, 40) (45, 50)
    //   sum HDP7*T = 720 + 1520 + 2250 = 4490
    //   sum T^2    = 900 + 1600 + 2500 = 5000
    //   k = 4490 / 5000 = 0.898
    //   residuals 24 - 26.94 = -2.94, 38 - 35.92 = 2.08, 45 - 44.9 = 0.1
    //   rmse = sqrt((8.6436 + 4.3264 + 0.01) / 3) = sqrt(12.98 / 3)
    test('M1 fits k on clean weeks and reports every week', () {
      final r = _calibrate(_weeks(_weekly), events: [0, 63]);
      const e = WeekExclusion.nearEvent;
      expect(r.weeks.map((w) => w.excluded), [
        e,
        e,
        e,
        null,
        null,
        WeekExclusion.unobserved,
        null,
        e,
        e,
        e,
      ]);
      expect(r.weeks[3].start, _d(21));
      expect(r.weeks[3].end, _d(27));
      expect(r.weeks[3].ageWk, 23);
      expect(r.weeks[3].target, _is(30));
      expect(r.usedWeeks, 3);
      expect(r.k, _is(0.898));
      expect(r.rmse, _is(sqrt(12.98 / 3)));
    });

    // The window is 14 days on both sides: week 6 (days 42..48) is dirtied by
    // day 28 (42 - 14) and day 62 (48 + 14), not by day 27 or day 63.
    test('M1 clean window boundaries', () {
      WeekExclusion? week6(int alert) =>
          _calibrate(_weeks(_weekly), alerts: [alert]).weeks[6].excluded;
      expect(week6(27), isNull);
      expect(week6(28), WeekExclusion.nearAlert);
      expect(week6(62), WeekExclusion.nearAlert);
      expect(week6(63), isNull);
    });

    // Day 63: a drop of -5.1 is an alert (weeks 7..9 out), -5.0 is not.
    test('M1 a sudden drop counts as an alert', () {
      final drop = _calibrate(_weeks(_weekly, dHdp7: {63: -5.1}));
      expect(drop.weeks[7].excluded, WeekExclusion.nearAlert);
      expect(drop.weeks[6].excluded, isNull);
      final edge = _calibrate(_weeks(_weekly, dHdp7: {63: -5.0}));
      expect(edge.weeks[7].excluded, isNull);
    });

    test('M1 no clean week leaves k null', () {
      final r = _calibrate(_weeks(_weekly), events: [0, 21, 42, 63]);
      expect(r.usedWeeks, 0);
      expect(r.k, isNull);
      expect(r.rmse, isNull);
      expect(_calibrate(const []).k, isNull);
      // Six days are not a week.
      expect(_calibrate(_weeks([24]).sublist(0, 6)).weeks, isEmpty);
      // No egg in any clean week: k would be 0, which is no baseline.
      expect(_calibrate(_weeks([0, 0])).k, isNull);
    });

    test('M1 weeks off the curve or with T = 0 are not used', () {
      final r = calibrateCohort(
        days: _weeks([5, 24, 30]), // ages 20, 21, 22
        curve: _curve([(20, 0), (21, 30)]),
        eventDates: const [],
        alertDates: const [],
        params: _params,
      );
      expect(r.weeks.map((w) => w.excluded), [
        WeekExclusion.noTarget,
        null,
        WeekExclusion.noTarget,
      ]);
      expect(r.k, _is(0.8)); // 24 / 30
    });

    // Cohort A: week (24, 30). Cohort B: week (38, 40).
    //   k = (720 + 1520) / (900 + 1600) = 2240 / 2500 = 0.896
    test('M1 pools the clean weeks of several cohorts', () {
      final r = _calibrate(_weeks(_weekly), events: [0, 63]);
      expect(fitK([r.weeks[3], r.weeks[4], r.weeks[0]]), _is(0.896));
    });
  });

  group('M1 EWMA recursion', () {
    // z = 0.3 r + 0.7 z', z0 = 0, B = 63
    // day HDP7  r    z                              status
    //  0  -     -    -                              null
    //  1  63    0    0                              normal
    //  2  53   -10   -3 + 0      = -3               waspada (on -a)
    //  3  -     -    -3 (carried)                   null
    //  4  53   -10   -3 + -2.1   = -5.1             waspada
    //  5  53   -10   -3 + -3.57  = -6.57            turun
    //  6  63    0     0 + -4.599 = -4.599           waspada
    //  7  73   +10    3 + -3.2193 = -0.2193         normal
    test('M1 carries z over unobserved days', () {
      final hdp7 = <double?>[null, 63, 53, null, 53, 53, 63, 73];
      final out = _status([
        for (var n = 0; n < hdp7.length; n++) _day(n, hdp7: hdp7[n]),
      ]);
      expect(out.map((d) => d.residual), [
        null,
        _is(0),
        _is(-10),
        null,
        _is(-10),
        _is(-10),
        _is(0),
        _is(10),
      ]);
      expect(out.map((d) => d.ewma), [
        null,
        _is(0),
        _is(-3),
        _is(-3),
        _is(-5.1),
        _is(-6.57),
        _is(-4.599),
        _is(-0.2193),
      ]);
      const n = CohortStatus.normal, w = CohortStatus.waspada;
      expect(out.map((d) => d.status), [
        null,
        n,
        w,
        null,
        w,
        CohortStatus.turun,
        w,
        n,
      ]);
      expect(out[0].target, _is(70));
      expect(out[0].expected, _is(63));
      expect(out[7].date, _d(7));
    });

    // First residual -20: z = 0.3 * -20 + 0.7 * 0 = -6, on -b.
    test('M1 starts from the initial value, not the first residual', () {
      final out = _status([_day(0, hdp7: 43)]);
      expect(out.single.ewma, _is(-6));
      expect(out.single.status, CohortStatus.turun);
    });

    // Off the curve (age 81) or age unknown: no residual, z stays -3.
    test('M1 ages off the curve give no residual', () {
      final out = _status([
        _day(0, hdp7: 53),
        _day(1, hdp7: 20, age: 81),
        _day(2, hdp7: 20, age: null),
        _day(3, hdp7: 20, age: 81, dHdp7: -8),
      ]);
      for (final d in out.skip(1)) {
        expect(d.target, isNull);
        expect(d.expected, isNull);
        expect(d.residual, isNull);
        expect(d.ewma, _is(-3));
      }
      expect(out.map((d) => d.status).skip(1), [
        null,
        null,
        CohortStatus.turun,
      ]);
    });

    test('M1 without k only a sudden drop gives a status', () {
      final out = _status([
        _day(0, hdp7: 20, dHdp7: 0),
        _day(1, hdp7: 14, dHdp7: -6),
      ], k: null);
      expect(out[0].target, _is(70));
      expect(out.map((d) => d.expected), [null, null]);
      expect(out.map((d) => d.ewma), [null, null]);
      expect(out.map((d) => d.status), [null, CohortStatus.turun]);
      expect(() => _status(const [], k: 0), throwsArgumentError);
    });
  });

  group('M1 status boundaries', () {
    CohortStatus? status(double? z, [double? d]) =>
        statusFor(ewma: z, dHdp7: d, params: _params);

    test('M1 z against -a = -3 and -b = -6', () {
      expect(status(-2.999), CohortStatus.normal);
      expect(status(-3), CohortStatus.waspada);
      expect(status(-5.999), CohortStatus.waspada);
      expect(status(-6), CohortStatus.turun);
      expect(status(-6.001), CohortStatus.turun);
    });

    test('M1 rounding noise on a limit still counts as on it', () {
      expect(status(-3 + 1e-12), CohortStatus.waspada);
      expect(status(-6 + 1e-12), CohortStatus.turun);
      expect(status(0, -5 - 1e-12), CohortStatus.normal);
    });

    test('M1 dHDP7 is turun only strictly below -5', () {
      expect(status(0, -5), CohortStatus.normal);
      expect(status(0, -5.001), CohortStatus.turun);
      expect(status(-4, -5), CohortStatus.waspada);
      expect(status(-4, -5.001), CohortStatus.turun);
      expect(status(-6, 2), CohortStatus.turun);
    });

    test('M1 without z', () {
      expect(status(null), isNull);
      expect(status(null, -5), isNull);
      expect(status(null, -5.001), CohortStatus.turun);
    });
  });

  // 28 days of 7 eggs from 10 birds: HDP7 = 70 from day 6. Age 40 weeks, T = 70:
  // weeks 0..3 are clean, k = 1, every residual 0.
  test('M1 runs on computeIndicators output', () {
    final days = computeIndicators(
      cohort: (
        arrivalDate: _d(0),
        ageAtArrivalWk: 40,
        startCount: 10,
        closedDate: null,
      ),
      records: [
        for (var n = 0; n < 28; n++)
          (
            date: _d(n),
            eggsWhole: 7,
            eggsCracked: 0,
            feedKg: null,
            deaths: 0,
            culls: 0,
            added: 0,
          ),
      ],
      through: _d(27),
      params: IndicatorParams.fromJson(
        _json('assets/params/thresholds_v1.json'),
      ),
    );
    final report = calibrateCohort(
      days: days,
      curve: _flat,
      eventDates: const [],
      alertDates: const [],
      params: _params,
    );
    expect(report.usedWeeks, 4);
    expect(report.k, _is(1));
    final out = computeStatus(
      days: days,
      curve: _flat,
      k: report.k,
      params: _params,
    );
    expect(out.last.ewma, _is(0));
    expect(out.last.status, CohortStatus.normal);
  });
}
