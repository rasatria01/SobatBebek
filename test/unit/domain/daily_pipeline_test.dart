// O-01 alert transitions (T1-10 · M1): when a drop starts, ends and is due.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/curve/status.dart';
import 'package:sobat_bebek/domain/orchestrator/daily_pipeline.dart';
import 'package:sobat_bebek/domain/record_types.dart';

const turun = CohortStatus.turun;
const waspada = CohortStatus.waspada;
const normal = CohortStatus.normal;

/// A day as the alert rule reads it; not [counted] is a day without eggs.
typedef Day = ({CohortStatus? status, double? change, bool counted});

Day day(CohortStatus? status, [double? change]) =>
    (status: status, change: change, counted: true);

const Day gap = (status: null, change: null, counted: false);

DateTime date(int d) => DateTime.utc(2026, 3, 1 + d);

final params = AlertParams.fromJson(
  jsonDecode(File('assets/params/alerts_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// The day due for an alert, as an index into [history].
int? due(List<Day> history, {Set<int> alerted = const {}, int notBefore = 0}) {
  final found = dueAlert(
    days: [
      for (final (i, d) in history.indexed)
        (
          date: date(i),
          liveStart: 100,
          hdp: d.counted ? 60 : null,
          hdp7: null,
          dHdp7: d.change,
          crackPct7: null,
          feedG: null,
          mort7: null,
          ageWk: null,
        ),
    ],
    statuses: <DayStatus>[
      for (final (i, d) in history.indexed)
        (
          date: date(i),
          target: null,
          expected: null,
          residual: null,
          ewma: null,
          status: d.status,
        ),
    ],
    alerted: {for (final i in alerted) date(i)},
    notBefore: date(notBefore),
    maxGapDays: params.maxGapDays,
  );
  return found?.difference(date(0)).inDays;
}

void main() {
  test('O-01 flapping through waspada and a falling normal is one drop', () {
    final history = [
      day(turun, -6),
      day(waspada, 1),
      day(turun, -6),
      day(normal, -1),
      day(waspada),
      day(turun, -6),
    ];
    expect(due(history), 5);
    expect(due(history, alerted: {0}), isNull);
  });

  test('O-01 normal with production holding ends a drop', () {
    for (final over in [day(normal, 0), day(normal), day(null, 0)]) {
      expect(due([day(turun, -6), over, day(turun, -6)], alerted: {0}), 2);
    }
    for (final open in [day(normal, -1), day(waspada, 0), day(null, -1)]) {
      expect(due([day(turun, -6), open, day(turun, -6)], alerted: {0}), isNull);
    }
  });

  test('O-01 a long gap separates two drops, a short one does not', () {
    List<Day> history(int missing) => [
      day(turun, -6),
      for (var i = 0; i < missing; i++) gap,
      day(turun, -6),
    ];
    final longest = params.maxGapDays - 1; // counts exactly that far apart
    expect(due(history(longest), alerted: {0}), isNull);
    expect(due(history(longest + 1), alerted: {0}), longest + 2);
    // The alert of the day after the gap is still remembered.
    expect(due(history(longest + 1), alerted: {longest + 2}), isNull);
    // A drop that ends at a gap is still due while it is recent.
    expect(due([day(turun, -6), ...List.filled(9, gap), day(null)]), 0);
  });

  test('O-01 an alert on a corrected day does not hide a later drop', () {
    // Day 0 was alerted, then corrected: no status, production barely lower.
    expect(
      due([day(null, -1), day(null, -1), day(turun, -6)], alerted: {0}),
      2,
    );
  });
}
