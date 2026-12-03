// P1 indicators: hand-computed fixtures (P-02, P-03).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';

final _params = IndicatorParams.fromJson(
  jsonDecode(File('assets/params/thresholds_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// Day n of January 2026; day 1 is the arrival day in every fixture.
DateTime _d(int n) => DateTime.utc(2026, 1, n);

DayInput _r(
  int day, {
  int? w,
  int? k = 0,
  double? f,
  int? d = 0,
  int? x = 0,
  int? a = 0,
}) => (
  date: _d(day),
  eggsWhole: w,
  eggsCracked: k,
  feedKg: f,
  deaths: d,
  culls: x,
  added: a,
);

List<DayIndicators> _run(
  List<DayInput> records, {
  required int through,
  int start = 100,
  int? age = 20,
  DateTime? closed,
}) => computeIndicators(
  cohort: (
    arrivalDate: _d(1),
    ageAtArrivalWk: age,
    startCount: start,
    closedDate: closed,
  ),
  records: records,
  through: _d(through),
  params: _params,
);

Matcher _is(double v) => closeTo(v, 1e-9);

void main() {
  group('P1 gaps, added birds and culls', () {
    // L(t) = L(t-1) - D(t-1) - X(t-1) + A(t-1), starting at 100.
    // day  L    W  K  F     D  X  A    next L
    //  1   100  60 2  16    0  0  0    100
    //  2   100  61 1  15.5  1  0  0    99
    //  3   99   (no record)            99
    //  4   99   58 2  15    2  3  0    99-2-3 = 94
    //  5   94   55 0  14    0  0  10   94+10 = 104
    //  6   104  62 3  16.5  -  -  -    104 (nulls move no birds)
    //  7   104  63 1  16    1  0  0    103
    //  8   103  64 0  -     0  0  0    103
    final days = _run([
      _r(1, w: 60, k: 2, f: 16),
      _r(2, w: 61, k: 1, f: 15.5, d: 1),
      _r(4, w: 58, k: 2, f: 15, d: 2, x: 3),
      _r(5, w: 55, f: 14, a: 10),
      _r(6, w: 62, k: 3, f: 16.5, d: null, x: null, a: null),
      _r(7, w: 63, k: 1, f: 16, d: 1),
      _r(8, w: 64),
    ], through: 8);

    test('P1 live count carries across the gap and null movements', () {
      expect(days.map((e) => e.liveStart), [
        100, 100, 99, 99, 94, 104, 104, 103, //
      ]);
      expect(days.map((e) => e.date), [for (var n = 1; n <= 8; n++) _d(n)]);
    });

    test('P1 HDP per day; the gap day is null, not 0', () {
      expect(days[0].hdp, _is(62)); // (60+2)/100
      expect(days[1].hdp, _is(62)); // (61+1)/100
      expect(days[2].hdp, isNull);
      expect(days[3].hdp, _is(6000 / 99)); // (58+2)/99
      expect(days[4].hdp, _is(5500 / 94)); // 55/94
      expect(days[5].hdp, _is(62.5)); // 65/104
      expect(days[6].hdp, _is(6400 / 104)); // 64/104
    });

    test('P1 HDP7 needs 5 observed days and skips the gap', () {
      expect(days[4].hdp7, isNull); // days 1,2,4,5 = 4
      // days 1,2,4,5,6: eggs 62+62+60+55+65 = 304; L 100+100+99+94+104 = 497
      expect(days[5].hdp7, _is(30400 / 497));
      // + day 7: eggs 304+64 = 368; L 497+104 = 601
      expect(days[6].hdp7, _is(36800 / 601));
      // days 2..8: eggs 368-62+64 = 370; L 601-100+103 = 604
      expect(days[7].hdp7, _is(37000 / 604));
    });

    test('P1 crack % over the same observed days', () {
      expect(days[4].crackPct7, isNull);
      // days 1..7: cracked 2+1+2+0+3+1 = 9 of 368 eggs
      expect(days[6].crackPct7, _is(900 / 368));
      // days 2..8: cracked 9-2+0 = 7 of 370 eggs
      expect(days[7].crackPct7, _is(700 / 370));
    });

    test('P1 feed g per bird per day', () {
      expect(days[0].feedG, _is(160)); // 16000/100
      expect(days[2].feedG, isNull); // gap
      expect(days[4].feedG, _is(14000 / 94));
      expect(days[7].feedG, isNull); // feed not recorded
    });

    test('P1 7-day mortality over L at the window start', () {
      expect(days[5].mort7, isNull); // window starts before arrival
      // days 1..7, deaths seen on 1,2,4,5,7: 0+1+2+0+1 = 4; L(day 1) = 100
      expect(days[6].mort7, _is(0.04));
      // days 2..8, seen on 2,4,5,7,8: 1+2+0+1+0 = 4; L(day 2) = 100
      expect(days[7].mort7, _is(0.04));
    });
  });

  group('P1 delta HDP7', () {
    // 100 birds, no movements. 70 eggs a day on days 1..6, 63 on days 8..13;
    // days 7 and 14 have no record.
    final days = _run([
      for (var n = 1; n <= 6; n++) _r(n, w: 70),
      for (var n = 8; n <= 13; n++) _r(n, w: 63),
    ], through: 14);

    test('P1 delta compares calendar days 7 apart, gaps included', () {
      expect(days[6].hdp7, _is(70)); // day 7: 6 * 70 / 600
      expect(days[13].hdp7, _is(63)); // day 14: 6 * 63 / 600
      expect(days[13].dHdp7, _is(-7));
      // day 13 window 7..13: 6 * 63 = 378/600 = 63; day 6 window 1..6 = 70
      expect(days[12].dHdp7, _is(-7));
      // day 12 window 6..12: 70 + 5*63 = 385/600; day 5: days 1..5 = 70
      expect(days[11].dHdp7, _is(38500 / 600 - 70));
    });

    test('P1 delta is null when either HDP7 is null', () {
      expect(days[10].hdp7, isNotNull);
      expect(days[10].dHdp7, isNull); // day 4 has only 4 observed days
      expect(days[5].dHdp7, isNull); // nothing 7 days before day 6
    });
  });

  group('P1 missing values', () {
    test('P1 a null egg column drops the day from HDP and HDP7', () {
      final days = _run([
        for (var n = 1; n <= 5; n++) _r(n, w: 50),
        _r(6, w: 90, k: null, f: 10),
        _r(7, w: null, k: 4),
      ], through: 7);
      expect(days[5].hdp, isNull);
      expect(days[6].hdp, isNull);
      expect(days[5].feedG, _is(100)); // feed is still observed
      expect(days[6].hdp7, _is(50)); // days 1..5: 250/500
      expect(days[6].crackPct7, _is(0));
    });

    test('P1 fewer than 5 recorded deaths gives null mortality, not 0', () {
      final days = _run([
        for (var n = 1; n <= 4; n++) _r(n, w: 50),
        for (var n = 5; n <= 7; n++) _r(n, w: 50, d: null),
      ], through: 7);
      expect(days[6].hdp7, _is(50));
      expect(days[6].mort7, isNull);
    });

    test('P1 no eggs at all: HDP 0 is observed, crack % is undefined', () {
      final days = _run([for (var n = 1; n <= 5; n++) _r(n, w: 0)], through: 5);
      expect(days[4].hdp7, 0);
      expect(days[4].crackPct7, isNull);
    });

    test('P1 a day with no record can still have HDP7', () {
      final days = _run([
        for (var n = 1; n <= 5; n++) _r(n, w: 50),
      ], through: 8);
      expect(days[6].hdp7, _is(50)); // days 1..5
      expect(days[7].hdp7, isNull); // days 2..5 = 4
    });
  });

  group('P1 cohort closing and empty cohort', () {
    // 50 birds lay 30 a day; all 50 are culled on day 7.
    final records = [
      for (var n = 1; n <= 6; n++) _r(n, w: 30),
      _r(7, w: 30, x: 50),
      for (var n = 8; n <= 14; n++) _r(n, w: 0, f: 0),
    ];

    test('P1 the closing day is the last one; later records are ignored', () {
      final days = _run(records, through: 14, start: 50, closed: _d(7));
      expect(days.length, 7);
      expect(days.last.date, _d(7));
      expect(days.last.liveStart, 50); // the cull counts from the next day
      expect(days.last.hdp7, _is(60)); // 210/350
      expect(days.last.mort7, 0); // culls are not deaths
    });

    test('P1 zero live birds gives null rates and leaves HDP7 sums', () {
      final days = _run(records, through: 14, start: 50);
      expect(days[7].liveStart, 0);
      expect(days[7].hdp, isNull);
      expect(days[7].feedG, isNull);
      expect(days[7].hdp7, _is(60)); // days 2..7: 180/300
      expect(days[9].hdp7, isNull); // days 4..7 = 4
      expect(days[7].mort7, 0); // window starts day 2 with 50 birds
      expect(days[13].mort7, isNull); // window starts day 8 with 0 birds
    });

    test('P1 live count stops at zero, then added birds count', () {
      final days = _run([_r(1, d: 7), _r(2, a: 3)], through: 3, start: 5);
      expect(days.map((e) => e.liveStart), [5, 0, 3]);
    });
  });

  group('P1 age and dates', () {
    test('P1 age is arrival age plus completed weeks', () {
      final days = _run([], through: 15);
      expect(days[0].ageWk, 20);
      expect(days[6].ageWk, 20);
      expect(days[7].ageWk, 21);
      expect(days[14].ageWk, 22);
      expect(_run([], through: 1, age: null).single.ageWk, isNull);
    });

    test('P1 works across a month end with Jakarta date labels', () {
      final days = computeIndicators(
        cohort: (
          arrivalDate: DateTime.utc(2026, 2, 27),
          ageAtArrivalWk: null,
          startCount: 10,
          closedDate: null,
        ),
        records: const [],
        // 20:00 UTC on 28 Feb is already 1 Mar in Jakarta.
        through: jakartaDate(DateTime.utc(2026, 2, 28, 20)),
        params: _params,
      );
      expect(days.map((e) => e.date.day), [27, 28, 1]);
    });

    test('P1 nothing before arrival', () {
      expect(_run([], through: 5, closed: DateTime.utc(2025, 12, 31)), isEmpty);
    });

    test('P1 rejects instants and duplicate days', () {
      expect(() => _run([_r(1), _r(1)], through: 2), throwsArgumentError);
      expect(
        () => computeIndicators(
          cohort: (
            arrivalDate: DateTime(2026),
            ageAtArrivalWk: null,
            startCount: 1,
            closedDate: null,
          ),
          records: const [],
          through: _d(1),
          params: _params,
        ),
        throwsArgumentError,
      );
    });
  });

  group('P1 parameters', () {
    test('P1 min observed days comes from thresholds_v1.json', () {
      expect(_params.minObservedDays, 5);
    });

    test('P1 rejects a missing or out-of-range value', () {
      for (final bad in [null, 0, 8, '5']) {
        expect(
          () => IndicatorParams.fromJson({
            'indicators': {'min_observed_days': bad},
          }),
          throwsFormatException,
        );
      }
    });
  });
}
