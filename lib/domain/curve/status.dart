// M1 early warning (M-02): baseline B = k·T, residual, EWMA and status.

import '../indicators/indicators.dart';
import '../record_types.dart';
import 'curve.dart';

typedef DayStatus = ({
  DateTime date,
  double? target, // T(age), %
  double? expected, // baseline B(age) = k * T(age), %
  double? residual, // HDP7 - B, points
  double? ewma, // z; null until the first residual
  CohortStatus? status, // null when it cannot be judged
});

// Percentages come out of divisions, so a value that is on a limit by hand can
// miss it by a rounding error.
const _eps = 1e-9;

/// Status of one day. [ewma] is z only on a day that has a residual, else null.
///
/// Turun if z <= -b or ΔHDP7 < -5 (the limits are parameters); waspada if
/// -b < z <= -a; otherwise normal. Without z the drop rule can still say turun,
/// but nothing can say normal: the result is null.
CohortStatus? statusFor({
  required double? ewma,
  required double? dHdp7,
  required CurveParams params,
}) {
  if (isSuddenDrop(dHdp7, params)) return CohortStatus.turun;
  if (ewma == null) return null;
  if (ewma <= -params.turunPoints + _eps) return CohortStatus.turun;
  if (ewma <= -params.waspadaPoints + _eps) return CohortStatus.waspada;
  return CohortStatus.normal;
}

bool isSuddenDrop(double? dHdp7, CurveParams params) =>
    dHdp7 != null && dHdp7 < params.turunDHdp7Below - _eps;

/// One entry per entry of [days], which must be the whole output of
/// computeIndicators (oldest first, from arrival): z depends on all of it.
///
/// [k] is null until calibrated; then there is no baseline, residual or z.
/// A day without a residual (HDP7 unobserved, age unknown or off the curve, no
/// k) leaves z as it was: no update and no decay. z is carried in the output,
/// but that day's status is not judged from it.
List<DayStatus> computeStatus({
  required List<DayIndicators> days,
  required BreedCurve curve,
  required double? k,
  required CurveParams params,
}) {
  if (k != null && !(k > 0 && k.isFinite)) {
    throw ArgumentError.value(k, 'k', 'must be positive');
  }
  double? z;
  return [
    for (final day in days)
      () {
        final target = curve.targetAt(day.ageWk);
        final expected = target == null || k == null ? null : k * target;
        final hdp7 = day.hdp7;
        final residual = hdp7 == null || expected == null
            ? null
            : hdp7 - expected;
        if (residual != null) {
          z =
              params.lambda * residual +
              (1 - params.lambda) * (z ?? params.initialEwma);
        }
        return (
          date: day.date,
          target: target,
          expected: expected,
          residual: residual,
          ewma: z,
          status: statusFor(
            ewma: residual == null ? null : z,
            dHdp7: day.dHdp7,
            params: params,
          ),
        );
      }(),
  ];
}
