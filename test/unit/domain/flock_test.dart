// P1 flock indicator (O-03, G2): hand-computed fixtures.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/indicators/flock.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';

const _params = IndicatorParams(minObservedDays: 5);

final _end = DateTime.utc(2026, 3, 28);

/// [ago] days before the last day of the window.
FlockDay _d(int ago, {int live = 100, int? whole = 60, int? cracked = 0}) => (
  date: _end.subtract(Duration(days: ago)),
  liveStart: live,
  eggsWhole: whole,
  eggsCracked: cracked,
);

FlockHdp _run(List<FlockDay> days) =>
    flockHdp(days: days, through: _end, params: _params);

void main() {
  test('P1 O-03 pools eggs and birds over cohort-days', () {
    // 5 days x (100 birds, 60 + 10 eggs) and 5 days x (300 birds, 90 eggs):
    // (350 + 450) / (500 + 1500) = 40 %, not the mean of 70 and 30.
    final out = _run([
      for (var i = 0; i < 5; i++) _d(i, cracked: 10),
      for (var i = 0; i < 5; i++) _d(i, live: 300, whole: 90),
    ]);
    expect(out.hdp, closeTo(40, 1e-9));
    expect(out.observedDays, 5);
  });

  test('P1 O-03 a missing count adds neither eggs nor birds', () {
    final out = _run([
      for (var i = 0; i < 5; i++) _d(i),
      _d(5, whole: null),
      _d(6, cracked: null),
      _d(7, live: 0),
    ]);
    expect(out.hdp, closeTo(60, 1e-9));
    expect(out.observedDays, 5);
  });

  test('P1 O-03 only the 28 days ending on the last day count', () {
    final out = _run([
      for (var i = 23; i < 28; i++) _d(i),
      _d(28, whole: 0),
      _d(-1, whole: 0),
    ]);
    expect(out.hdp, closeTo(60, 1e-9));
    expect(out.observedDays, 5);
  });

  test('P1 O-03 too few observed days give null, never 0', () {
    expect(_run([for (var i = 0; i < 4; i++) _d(i)]).hdp, isNull);
    expect(_run([]), (hdp: null, observedDays: 0));
  });
}
