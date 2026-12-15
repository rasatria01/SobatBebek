// P1 evidence (P-04): hand-computed fixtures at and around each threshold.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/curve/curve.dart';
import 'package:sobat_bebek/domain/curve/status.dart';
import 'package:sobat_bebek/domain/evidence/evidence.dart';
import 'package:sobat_bebek/domain/evidence/extraction.dart';
import 'package:sobat_bebek/domain/evidence/params.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/photo/photo_signs.dart';
import 'package:sobat_bebek/domain/record_types.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _params = EvidenceParams.fromJson(_json('assets/params/bn_v1.json'));

/// Day n, counted from 0 = 1 January 2026.
DateTime _d(int n) => DateTime.utc(2026, 1, 1 + n);

/// [count] days from day [from]; every figure not given is unobserved.
List<DayIndicators> _days(
  int count, {
  int from = 0,
  int live = 1000,
  double? Function(int n)? hdp7,
  double? Function(int n)? dHdp7,
  double? Function(int n)? crack,
  double? Function(int n)? feed,
  double? Function(int n)? mort,
}) => [
  for (var n = from; n < from + count; n++)
    (
      date: _d(n),
      liveStart: live,
      hdp: null,
      hdp7: hdp7?.call(n),
      dHdp7: dHdp7?.call(n),
      crackPct7: crack?.call(n),
      feedG: feed?.call(n),
      mort7: mort?.call(n),
      ageWk: 40,
    ),
];

EvidenceSet _evidence(
  int on, {
  List<DayIndicators>? days,
  double? target = 70,
  CohortStatus? status,
  List<List<DayIndicators>> others = const [],
  List<EventInput> events = const [],
  List<WeatherInput>? weather,
  bool? farmerSays,
}) {
  final own = days ?? _days(on + 1);
  return computeEvidence(
    date: _d(on),
    days: own,
    statuses: [
      for (final day in own)
        (
          date: day.date,
          target: target,
          expected: null,
          residual: null,
          ewma: null,
          status: status,
        ),
    ],
    farmCohorts: [own, ...others],
    events: events,
    params: _params,
    weather: weather,
    farmerSaysSuddenChange: farmerSays,
  );
}

List<bool?> _all(EvidenceSet e) => [
  for (final v in [e.e1, e.e2, e.e3, e.e4, e.e5, e.e6, e.e7, e.e8, e.e9])
    v.abnormal,
];

void main() {
  group('P1 evidence E1 sudden drop', () {
    Evidence e1(double? drop, CohortStatus? status) => _evidence(
      0,
      days: _days(1, dHdp7: (_) => drop),
      status: status,
    ).e1;

    test('P1 E1 at and around -3 points', () {
      const normal = CohortStatus.normal;
      expect(e1(-3.1, normal).abnormal, isTrue);
      expect(e1(-3, normal).abnormal, isTrue);
      // 60.1 - 63.1 is -2.9999999999999929 in binary; still on the limit.
      expect(e1(60.1 - 63.1, normal).abnormal, isTrue);
      expect(e1(-2.9, normal).abnormal, isFalse);
      expect(e1(-2.9, CohortStatus.waspada).abnormal, isFalse);
    });

    test('P1 E1 status turun is enough; normal needs both inputs', () {
      expect(e1(null, CohortStatus.turun).abnormal, isTrue);
      expect(e1(0, CohortStatus.turun).abnormal, isTrue);
      expect(e1(-3, null).abnormal, isTrue);
      expect(e1(-2.9, null).abnormal, isNull);
      expect(e1(null, CohortStatus.normal).abnormal, isNull);
      expect(e1(null, null).abnormal, isNull);
      expect(e1(-4, CohortStatus.turun).inputs, {
        'd_hdp7': -4.0,
        'status': 'turun',
      });
    });
  });

  group('P1 evidence E2 below target', () {
    // T = 70, window days 0..13, day 13 judged.
    Evidence e2(double? Function(int) hdp7, {int on = 13, double? t = 70}) =>
        _evidence(
          on,
          days: _days(on + 1, hdp7: hdp7),
          target: t,
        ).e2;

    test('P1 E2 at and around a mean gap of -5 points', () {
      expect(e2((_) => 65).abnormal, isTrue); // gap -5
      expect(e2((_) => 65.1).abnormal, isFalse); // gap -4.9
      expect(e2((_) => 64.9).abnormal, isTrue);
      // 7 days at -6 and 7 at -4: mean (-42 - 28) / 14 = -5.
      final mixed = e2((n) => n < 7 ? 64 : 66);
      expect(mixed.abnormal, isTrue);
      expect(mixed.inputs, {'mean_gap': -5.0, 'gap_days': 14});
    });

    // Day 14: days 1..14 count, day 0 (HDP7 0) is out of the window.
    test('P1 E2 averages the last 14 days only', () {
      expect(e2((n) => n == 0 ? 0 : 65.1, on: 14).abnormal, isFalse);
      // Day 1 is in: 13 * -4.9 + -70 = -133.7, mean -9.55.
      expect(e2((n) => n == 1 ? 0 : 65.1, on: 14).abnormal, isTrue);
    });

    test('P1 E2 needs 10 of the 14 days with HDP7 and target', () {
      final ten = e2((n) => n < 4 ? null : 60);
      expect(ten.abnormal, isTrue);
      expect(ten.inputs['gap_days'], 10);
      final nine = e2((n) => n < 5 ? null : 60);
      expect(nine.abnormal, isNull);
      expect(nine.inputs, {'mean_gap': null, 'gap_days': 9});
      expect(e2((_) => 60, t: null).abnormal, isNull);
      expect(e2((_) => null).abnormal, isNull);
    });
  });

  group('P1 evidence E3 high cracks', () {
    // Day 62 judged: history is days 0..55 (7..62 days before).
    Evidence e3(
      double? now, {
      double? Function(int)? history,
      int on = 62,
      double recent = 50, // days of the current window, never in the median
    }) => _evidence(
      on,
      days: _days(
        on + 1,
        crack: (n) => n == on
            ? now
            : n > on - 7
            ? recent
            : history == null
            ? 3
            : history(n),
      ),
    ).e3;

    test('P1 E3 at and around 2 points above the median', () {
      expect(e3(5).abnormal, isTrue); // 5 - 3 = 2
      expect(e3(4.9).abnormal, isFalse);
      expect(e3(5.1).abnormal, isTrue);
      expect(e3(5).inputs, {
        'crack_pct7': 5.0,
        'median': 3.0,
        'median_days': 56,
      });
    });

    // 28 days at 2 and 28 at 4: median (2 + 4) / 2 = 3.
    test('P1 E3 median of an even history, 8 weeks long', () {
      final r = e3(5, history: (n) => n < 28 ? 2 : 4);
      expect(r.inputs['median'], 3.0);
      expect(r.abnormal, isTrue);
      // Day 63: days 1..56 count, day 0 does not.
      expect(e3(5, on: 63).inputs['median_days'], 56);
    });

    // Day 34: history is days 0..27, exactly 28 values.
    test('P1 E3 needs 28 days of history and a current figure', () {
      expect(e3(9, on: 34).abnormal, isTrue);
      final short = e3(9, on: 34, history: (n) => n == 0 ? null : 3);
      expect(short.abnormal, isNull);
      expect(short.inputs, {
        'crack_pct7': 9.0,
        'median': null,
        'median_days': 27,
      });
      expect(e3(null).abnormal, isNull);
    });
  });

  group('P1 evidence E4 feed intake off', () {
    // Day 28 judged: history is days 0..27.
    Evidence e4(double? now, {double? Function(int)? history}) => _evidence(
      28,
      days: _days(
        29,
        feed: (n) => n == 28
            ? now
            : history == null
            ? 150
            : history(n),
      ),
    ).e4;

    // Median 150 g, 10% is 15 g: more than that is abnormal.
    test('P1 E4 at and around 10% either side of the median', () {
      expect(e4(165).abnormal, isFalse);
      expect(e4(165.1).abnormal, isTrue);
      expect(e4(135).abnormal, isFalse);
      expect(e4(134.9).abnormal, isTrue);
      expect(e4(150).inputs, {
        'feed_g': 150.0,
        'median': 150.0,
        'median_days': 28,
      });
    });

    test('P1 E4 needs 14 days of history, today and a median above 0', () {
      expect(e4(200, history: (n) => n < 14 ? 150 : null).abnormal, isTrue);
      expect(e4(200, history: (n) => n < 13 ? 150 : null).abnormal, isNull);
      expect(e4(null).abnormal, isNull);
      expect(e4(150, history: (_) => 0).abnormal, isNull);
    });

    // Day 29: day 0 is 29 days back and drops out of the 4 weeks.
    test('P1 E4 looks back 4 weeks', () {
      final r = _evidence(29, days: _days(30, feed: (_) => 150)).e4;
      expect(r.inputs['median_days'], 28);
    });
  });

  group('P1 evidence E5 mortality up', () {
    // 1000 birds, day 62 judged. The farm's weekly windows end on days 55, 48,
    // 41, 34, 27, 20, 13 and 6 (1..8 weeks before). 10 deaths in each gives a
    // rate of 80 / 8000 = 0.01, so the limit is 0.02.
    Evidence e5(
      double? now, {
      double? weekly = 0.01,
      int weeks = 8,
      List<List<DayIndicators>> others = const [],
    }) => _evidence(
      62,
      days: _days(
        63,
        mort: (n) => n == 62
            ? now
            : n % 7 == 6 && n >= 62 - 7 * weeks
            ? weekly
            : null,
      ),
      others: others,
    ).e5;

    test('P1 E5 at and around twice the farm rate', () {
      expect(e5(0.02).abnormal, isTrue);
      expect(e5(0.019).abnormal, isFalse);
      expect(e5(0.021).abnormal, isTrue);
      expect(e5(0.02).inputs, {
        'mort7': 0.02,
        'deaths7': 20,
        'farm_rate7': 0.01,
        'farm_weeks': 8,
      });
    });

    // Another cohort of 3000 birds, 6 deaths a week: pooled
    // (10 + 6) / (1000 + 3000) = 0.004 per week, limit 0.008.
    test('P1 E5 pools the rate over all cohorts of the farm', () {
      final other = _days(
        63,
        live: 3000,
        mort: (n) => n % 7 == 6 && n < 62 ? 0.002 : null,
      );
      expect(e5(0.008, others: [other]).abnormal, isTrue);
      expect(e5(0.007, others: [other]).abnormal, isFalse);
      expect(e5(0.008, others: [other]).inputs['farm_rate7'], 0.004);
      expect(e5(0.008).abnormal, isFalse); // alone the limit is 0.02
    });

    // A cohort that arrived on day 20 and closed on day 48 is read by date:
    // its windows ending days 27, 34, 41, 48 (4 weeks) count.
    test('P1 E5 reads other cohorts by date', () {
      // Like computeIndicators, no mortality until a whole window has passed.
      final closed = _days(29, from: 20, mort: (n) => n < 26 ? null : 0.01);
      final r = e5(0.02, weekly: null, others: [closed]);
      expect(r.inputs['farm_weeks'], 4);
      expect(r.abnormal, isTrue);
    });

    // Day 69: the window ending day 6 is 9 weeks back.
    test('P1 E5 looks back 8 weeks', () {
      final r = _evidence(
        69,
        days: _days(70, mort: (n) => n == 6 || n == 69 ? 0.5 : null),
      ).e5;
      expect(r.inputs['farm_weeks'], 0);
      expect(r.abnormal, isNull);
    });

    // Rate 0: 2 deaths are abnormal, 1 or none are not.
    test('P1 E5 with a farm rate of zero needs 2 deaths', () {
      expect(e5(0.002, weekly: 0).abnormal, isTrue);
      expect(e5(0.001, weekly: 0).abnormal, isFalse);
      expect(e5(0, weekly: 0).abnormal, isFalse);
    });

    // 1 death is 10 times a rate of 0.0001 but under the minimum.
    test('P1 E5 one death is never abnormal', () {
      expect(e5(0.001, weekly: 0.0001).abnormal, isFalse);
      expect(e5(0.002, weekly: 0.0001).abnormal, isTrue);
    });

    test('P1 E5 needs 4 weeks of farm history and a current figure', () {
      expect(e5(0.05, weeks: 4).abnormal, isTrue);
      expect(e5(0.05, weeks: 3).abnormal, isNull);
      expect(e5(0, weeks: 3).abnormal, isNull);
      expect(e5(null).abnormal, isNull);
    });
  });

  group('P1 evidence E6 weather stress', () {
    // Day 10 judged. Lists run backwards from it: [0] is day 10, null = no
    // value that day.
    Evidence e6(List<double?> temps, List<double?> rains) => _evidence(
      10,
      weather: [
        for (var n = 0; n < 6; n++)
          (
            date: _d(10 - n),
            tMax: n < temps.length ? temps[n] : null,
            rainMm: n < rains.length ? rains[n] : null,
          ),
      ],
    ).e6;
    const cool = [30.0, 30.0, 30.0, 30.0, 30.0];
    const dry = [0.0, 0.0, 0.0];

    test('P1 E6 heat at and around 33 C on 2 of 5 days', () {
      expect(e6([33, 30, 30, 30, 33], dry).abnormal, isTrue);
      expect(e6([32.9, 30, 30, 30, 32.9], dry).abnormal, isFalse);
      expect(e6([33, 30, 30, 30, 30], dry).abnormal, isFalse);
      expect(e6([33, 30, 30, 30, 30, 40], dry).abnormal, isFalse); // 6th day
    });

    test('P1 E6 heavy rain at and around 50 mm in the last 3 days', () {
      expect(e6(cool, [0, 0, 50]).abnormal, isTrue);
      expect(e6(cool, [0, 0, 49.9]).abnormal, isFalse);
      expect(e6(cool, [0, 0, 0, 80]).abnormal, isFalse); // 4th day
    });

    test('P1 E6 met by observed days despite gaps', () {
      expect(e6([34, null, 34], []).abnormal, isTrue);
      expect(e6([], [null, 60]).abnormal, isTrue);
    });

    test('P1 E6 normal only when the missing days could not meet it', () {
      // One temperature missing and none hot: at most 1 hot day.
      expect(e6([30, 30, 30, 30, null], dry).abnormal, isFalse);
      // One hot and one missing could be 2.
      expect(e6([33, 30, 30, 30, null], dry).abnormal, isNull);
      // Two missing could both be hot.
      expect(e6([30, 30, 30], dry).abnormal, isNull);
      // A missing rain day could have been heavy.
      expect(e6(cool, [0, 0, null]).abnormal, isNull);
      expect(e6(cool, []).abnormal, isNull);
      expect(e6([], dry).abnormal, isNull);
    });

    test('P1 E6 no weather is unobserved', () {
      expect(_evidence(10).e6.abnormal, isNull);
      expect(_evidence(10, weather: []).e6.abnormal, isNull);
      expect(e6(cool, dry).inputs, {
        'hot_days': 0,
        'temp_days': 5,
        'heavy_rain_days': 0,
        'rain_days': 3,
      });
    });

    test('P1 E6 rejects two entries for one day', () {
      final w = (date: _d(10), tMax: 30.0, rainMm: 0.0);
      expect(() => _evidence(10, weather: [w, w]), throwsArgumentError);
    });
  });

  group('P1 evidence E9 feed changed', () {
    // Day 20 judged: the 14 days are 7..20.
    Evidence e9(List<(int, EventType)> events, {bool? says}) => _evidence(
      20,
      events: [for (final (n, type) in events) (date: _d(n), type: type)],
      farmerSays: says,
    ).e9;
    const sudden = EventType.feedChangeSudden;
    const gradual = EventType.feedChangeGradual;

    test('P1 E9 sudden change inside and outside 14 days', () {
      expect(e9([(20, sudden)]).abnormal, isTrue);
      expect(e9([(7, sudden)]).abnormal, isTrue);
      expect(e9([(6, sudden)]).abnormal, isNull);
      expect(e9([(21, sudden)]).abnormal, isNull);
      expect(e9([(7, sudden), (9, sudden)]).inputs, {
        'sudden_change_on': '2026-01-10',
        'gradual_change_on': null,
        'farmer_says_sudden': null,
      });
    });

    test('P1 E9 normal needs a gradual change or the farmer saying no', () {
      expect(e9([(7, gradual)]).abnormal, isFalse);
      expect(e9([(6, gradual)]).abnormal, isNull);
      expect(e9([(7, gradual), (8, sudden)]).abnormal, isTrue);
      expect(e9([], says: false).abnormal, isFalse);
      expect(e9([], says: true).abnormal, isTrue);
      expect(e9([(8, sudden)], says: false).abnormal, isTrue);
      expect(e9([]).abnormal, isNull);
      expect(e9([(20, EventType.birdsAdded)]).abnormal, isNull);
    });
  });

  group('P1 evidence missing inputs', () {
    test('P1 a cohort without any record is unobserved throughout', () {
      final days = computeIndicators(
        cohort: (
          arrivalDate: _d(0),
          ageAtArrivalWk: 30,
          startCount: 100,
          closedDate: null,
        ),
        records: const [],
        through: _d(70),
        params: IndicatorParams.fromJson(
          _json('assets/params/thresholds_v1.json'),
        ),
      );
      final statuses = computeStatus(
        days: days,
        curve: breedCurvesFromJson(
          _json('assets/params/curves_v1.json'),
        )['placeholder']!,
        k: 1,
        params: CurveParams.fromJson(_json('assets/params/thresholds_v1.json')),
      );
      final r = computeEvidence(
        date: _d(70),
        days: days,
        statuses: statuses,
        farmCohorts: [days],
        events: const [],
        params: _params,
      );
      expect(_all(r), List<bool?>.filled(9, null));
    });

    test('P1 a day outside the cohort life is unobserved from records', () {
      final days = _days(
        63,
        hdp7: (_) => 10,
        dHdp7: (_) => -20,
        crack: (_) => 3,
        feed: (_) => 150,
        mort: (_) => 0.5,
      );
      for (final on in [-1, 63]) {
        final r = _evidence(on, days: days, status: CohortStatus.turun);
        expect(_all(r), List<bool?>.filled(9, null), reason: 'day $on');
      }
    });

    test('P1 E7 and E8 are empty slots', () {
      final r = _evidence(0);
      expect(r.e7, unobservedEvidence);
      expect(r.e8, unobservedEvidence);
    });

    test('P1 rejects dates with a time and misaligned statuses', () {
      expect(
        () => _evidence(
          0,
          events: [(date: DateTime.utc(2026, 1, 1, 8), type: EventType.moved)],
        ),
        throwsArgumentError,
      );
      expect(
        () => computeEvidence(
          date: _d(0),
          days: _days(1),
          statuses: const [],
          farmCohorts: const [],
          events: const [],
          params: _params,
        ),
        throwsArgumentError,
      );
    });
  });

  group('P1 evidence parameters', () {
    test('P1 shipped values are marked as starting or placeholder', () {
      final json = _json('assets/params/bn_v1.json');
      final rules = json['evidence'] as Map<String, dynamic>;
      for (final rule in rules.values.cast<Map<String, dynamic>>()) {
        expect(rule['source'], startsWith('starting value'));
      }
      expect(
        (rules['e6_weather_stress'] as Map)['heavy_rain_mm_source'],
        startsWith('PLACEHOLDER'),
      );
      expect(_params.heavyRainMm, 50);
    });

    test('P1 rejects a missing or out-of-range rule', () {
      final rules = _json('assets/params/bn_v1.json')['evidence'] as Map;
      expect(() => EvidenceParams.fromJson({}), throwsFormatException);
      for (final bad in <Map<String, Object>>[
        {
          'e9_feed_changed': {'window_days': 0},
        },
        {
          'e1_sudden_drop': {'d_hdp7_at_most': 3},
        },
        {
          'e2_below_target': {
            'window_days': 14,
            'min_days': 15,
            'mean_gap_at_most': -5,
          },
        },
      ]) {
        expect(
          () => EvidenceParams.fromJson({
            'evidence': {...rules, ...bad},
          }),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
  });

  test('P-04 E7 a reported symptom is abnormal, none is unobserved', () {
    Evidence e7(Set<Symptom> symptoms) => computeEvidence(
      date: _d(0),
      days: const [],
      statuses: const [],
      farmCohorts: const [],
      events: const [],
      params: _params,
      symptoms: symptoms,
    ).e7;
    expect(e7(const {}), unobservedEvidence);
    final found = e7({Symptom.lethargy, Symptom.diarrhoea});
    expect(found.abnormal, isTrue);
    expect(found.inputs, {
      'symptoms': ['diarrhoea', 'lethargy'],
    });
  });

  test('M3 E8: a sure photo sign is abnormal, none is unobserved', () {
    Evidence e8(List<SeenSign> visual) => computeEvidence(
      date: _d(0),
      days: const [],
      statuses: const [],
      farmCohorts: const [],
      events: const [],
      params: _params,
      visual: visual,
    ).e8;

    expect(e8(const []), unobservedEvidence);
    final seen = e8([
      (code: 'ruffled_feathers', confidence: 0.904),
      (code: 'droppings_watery', confidence: 0.7),
    ]);
    expect(seen.abnormal, isTrue);
    expect(seen.inputs, {
      'signs': [
        {'code': 'droppings_watery', 'confidence': 0.7},
        {'code': 'ruffled_feathers', 'confidence': 0.9},
      ],
    });
  });
}
