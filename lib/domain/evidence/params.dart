// P1 evidence parameters (P-04): the "evidence" section of bn_v*.json.
// All of them are starting values, tuned in OD-02.

class EvidenceParams {
  const EvidenceParams({
    required this.dropDHdp7AtMost,
    required this.targetWindowDays,
    required this.targetMinDays,
    required this.targetMeanGapAtMost,
    required this.crackBaselineDays,
    required this.crackMinBaselineDays,
    required this.crackPointsAbove,
    required this.feedBaselineDays,
    required this.feedMinBaselineDays,
    required this.feedFractionAbove,
    required this.mortBaselineWeeks,
    required this.mortMinBaselineWeeks,
    required this.mortTimesFarmRate,
    required this.mortMinDeaths,
    required this.heatTMax,
    required this.heatDays,
    required this.heatWindowDays,
    required this.rainWindowDays,
    required this.heavyRainMm,
    required this.feedChangeWindowDays,
  });

  factory EvidenceParams.fromJson(Map<String, dynamic> json) {
    if (json['evidence']
        case {
          'e1_sudden_drop': {'d_hdp7_at_most': final num drop},
          'e2_below_target': {
            'window_days': final int targetWindow,
            'min_days': final int targetMin,
            'mean_gap_at_most': final num gap,
          },
          'e3_high_cracks': {
            'baseline_days': final int crackBase,
            'min_baseline_days': final int crackMin,
            'points_above_median': final num points,
          },
          'e4_feed_off': {
            'baseline_days': final int feedBase,
            'min_baseline_days': final int feedMin,
            'fraction_from_median_above': final num fraction,
          },
          'e5_mortality_up': {
            'baseline_weeks': final int mortBase,
            'min_baseline_weeks': final int mortMin,
            'times_farm_rate': final num times,
            'min_deaths': final int deaths,
          },
          'e6_weather_stress': {
            'heat_t_max_c': final num tMax,
            'heat_days': final int heatDays,
            'heat_window_days': final int heatWindow,
            'rain_window_days': final int rainWindow,
            'heavy_rain_mm': final num rain,
          },
          'e9_feed_changed': {'window_days': final int changeWindow},
        }
        when drop < 0 &&
            targetMin >= 1 &&
            targetWindow >= targetMin &&
            gap < 0 &&
            crackMin >= 1 &&
            crackBase >= crackMin &&
            points > 0 &&
            feedMin >= 1 &&
            feedBase >= feedMin &&
            fraction > 0 &&
            mortMin >= 1 &&
            mortBase >= mortMin &&
            times > 1 &&
            deaths >= 1 &&
            heatDays >= 1 &&
            heatWindow >= heatDays &&
            rainWindow >= 1 &&
            rain > 0 &&
            changeWindow >= 1) {
      return EvidenceParams(
        dropDHdp7AtMost: drop.toDouble(),
        targetWindowDays: targetWindow,
        targetMinDays: targetMin,
        targetMeanGapAtMost: gap.toDouble(),
        crackBaselineDays: crackBase,
        crackMinBaselineDays: crackMin,
        crackPointsAbove: points.toDouble(),
        feedBaselineDays: feedBase,
        feedMinBaselineDays: feedMin,
        feedFractionAbove: fraction.toDouble(),
        mortBaselineWeeks: mortBase,
        mortMinBaselineWeeks: mortMin,
        mortTimesFarmRate: times.toDouble(),
        mortMinDeaths: deaths,
        heatTMax: tMax.toDouble(),
        heatDays: heatDays,
        heatWindowDays: heatWindow,
        rainWindowDays: rainWindow,
        heavyRainMm: rain.toDouble(),
        feedChangeWindowDays: changeWindow,
      );
    }
    throw const FormatException(
      'evidence: a rule is missing, mistyped or out of range',
    );
  }

  /// E1: abnormal when ΔHDP7 is at or below this (negative) number of points.
  final double dropDHdp7AtMost;

  /// E2: days averaged, the day itself included.
  final int targetWindowDays;
  final int targetMinDays;

  /// E2: abnormal when mean HDP7 - T is at or below this (negative) number.
  final double targetMeanGapAtMost;

  /// E3: length of the history before the current 7 days.
  final int crackBaselineDays;
  final int crackMinBaselineDays;
  final double crackPointsAbove;

  /// E4: length of the history before the day itself.
  final int feedBaselineDays;
  final int feedMinBaselineDays;

  /// E4: abnormal when strictly further than this share of the median.
  final double feedFractionAbove;

  /// E5: whole weeks before the current 7 days.
  final int mortBaselineWeeks;
  final int mortMinBaselineWeeks;
  final double mortTimesFarmRate;

  /// E5: fewer deaths than this in the 7 days is never abnormal.
  final int mortMinDeaths;

  /// E6: degrees Celsius.
  final double heatTMax;
  final int heatDays;
  final int heatWindowDays;
  final int rainWindowDays;

  /// E6: rainfall of one day that counts as heavy. Placeholder.
  final double heavyRainMm;

  /// E9: days looked back, the day itself included.
  final int feedChangeWindowDays;
}
