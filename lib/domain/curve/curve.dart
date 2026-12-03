// M1 curves (M-01): target curve T(age) per breed and the M1 parameters.
// Both are versioned data: curves_v*.json and the "curve" section of
// thresholds_v*.json.

typedef CurvePoint = ({int ageWk, double hdp});

/// Target curve T(age) of one breed profile: HDP % by age in weeks.
class BreedCurve {
  const BreedCurve({
    required this.id,
    required this.name,
    required this.source,
    required this.isPlaceholder,
    required this.points,
  });

  factory BreedCurve.fromJson(Object? json) {
    if (json
        case {
          'id': final String id,
          'name': final String name,
          'source': final String source,
          'placeholder': final bool placeholder,
          'points': final List<dynamic> raw,
        }
        when raw.length >= 2) {
      final points = <CurvePoint>[];
      for (final p in raw) {
        if (p case {'age_wk': final int age, 'hdp': final num hdp}
            when hdp >= 0 && hdp <= 100) {
          if (points.isEmpty || age > points.last.ageWk) {
            points.add((ageWk: age, hdp: hdp.toDouble()));
            continue;
          }
        }
        throw FormatException(
          'curve $id: points need rising age_wk and hdp 0..100',
        );
      }
      return BreedCurve(
        id: id,
        name: name,
        source: source,
        isPlaceholder: placeholder,
        points: List.unmodifiable(points),
      );
    }
    throw const FormatException(
      'curve profile needs id, name, source, placeholder and 2 or more points',
    );
  }

  final String id;
  final String name;
  final String source;

  /// True while the numbers are made up and must not be read as a reference.
  final bool isPlaceholder;

  /// Rising by age.
  final List<CurvePoint> points;

  /// T(age), linear between points. Null when the age is unknown or outside
  /// the curve: it is never extrapolated.
  double? targetAt(int? ageWk) {
    if (ageWk == null || ageWk < points.first.ageWk) return null;
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      if (ageWk <= b.ageWk) {
        return a.hdp +
            (b.hdp - a.hdp) * (ageWk - a.ageWk) / (b.ageWk - a.ageWk);
      }
    }
    return null;
  }
}

/// The breed profiles of a decoded curves_v*.json, by id.
Map<String, BreedCurve> breedCurvesFromJson(Map<String, dynamic> json) {
  final raw = json['profiles'];
  if (raw is! List || raw.isEmpty) {
    throw const FormatException('curves: profiles must be a non-empty list');
  }
  final curves = <String, BreedCurve>{};
  for (final p in raw) {
    final curve = BreedCurve.fromJson(p);
    if (curves.containsKey(curve.id)) {
      throw FormatException('curves: duplicate profile id ${curve.id}');
    }
    curves[curve.id] = curve;
  }
  return curves;
}

class CurveParams {
  const CurveParams({
    required this.lambda,
    required this.initialEwma,
    required this.waspadaPoints,
    required this.turunPoints,
    required this.turunDHdp7Below,
    required this.cleanWindowDays,
  });

  /// Reads the "curve" section of a decoded thresholds_v*.json.
  factory CurveParams.fromJson(Map<String, dynamic> json) {
    if (json['curve']
        case {
          'ewma_lambda': final num lambda,
          'ewma_initial': final num initial,
          'waspada_points': final num a,
          'turun_points': final num b,
          'turun_d_hdp7_below': final num drop,
          'clean_window_days': final int window,
        }
        when lambda > 0 &&
            lambda <= 1 &&
            a > 0 &&
            b > a &&
            drop < 0 &&
            window >= 0) {
      return CurveParams(
        lambda: lambda.toDouble(),
        initialEwma: initial.toDouble(),
        waspadaPoints: a.toDouble(),
        turunPoints: b.toDouble(),
        turunDHdp7Below: drop.toDouble(),
        cleanWindowDays: window,
      );
    }
    throw const FormatException(
      'curve: needs 0 < ewma_lambda <= 1, ewma_initial, '
      '0 < waspada_points < turun_points, turun_d_hdp7_below < 0 and '
      'clean_window_days >= 0',
    );
  }

  /// EWMA weight of the newest residual.
  final double lambda;

  /// z before the first observed residual; 0 is "on the baseline".
  final double initialEwma;

  /// a: waspada when z <= -a.
  final double waspadaPoints;

  /// b: turun when z <= -b.
  final double turunPoints;

  /// Turun when ΔHDP7 is strictly below this (negative) number of points.
  final double turunDHdp7Below;

  /// A calibration week this close to an event or alert is not clean.
  final int cleanWindowDays;
}
