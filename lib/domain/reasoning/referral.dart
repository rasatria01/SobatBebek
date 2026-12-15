// R4 referral gate (R-04): risky cases go to a vet or Puskeswan with no
// treatment advice. Every rule is always on: no setting or file removes one,
// and the file can only keep the limits inside the ranges below.
//
// Missing data (null) is unknown, never "no": it does not fire a rule by
// itself, since nearly every case would then be referred, and it never cancels
// what another input shows. Rules that could not be ruled out are listed in
// [ReferralResult.unchecked], so that "no referral" is not read as "all clear".

import '../record_types.dart';

enum ReferralRule implements Coded {
  suddenDeaths('sudden_deaths'),
  nerveSigns('nerve_signs'),
  illnessLikely('illness_likely'),
  bleedingOrBreathing('bleeding_or_breathing'),
  asksForTreatment('asks_for_treatment');

  const ReferralRule(this.code);

  @override
  final String code;
}

/// What the gate looks at, for one cohort. Red-flag signs do not enter the
/// network; they come straight here.
///
/// [dailyDeaths] holds the deaths of each day under consideration, culls not
/// counted, null for a day without the figure. [pIllness] is P(C4) from K1.
/// The signs are true if reported, false if the farmer said no, null if not
/// asked or not extracted.
typedef ReferralFacts = ({
  Iterable<int?> dailyDeaths,
  double? pIllness,
  bool? nerveSigns,
  bool? bleedingSigns,
  bool? breathingSigns,
  bool? asksForTreatment,
});

typedef ReferralResult = ({
  Set<ReferralRule> fired,
  Set<ReferralRule> unchecked, // not fired, but an input was missing
});

extension Referral on ReferralResult {
  bool get referred => fired.isNotEmpty;

  /// Many birds died suddenly: also contact Puskeswan or Dinas Peternakan the
  /// same day.
  bool get sameDayContact => fired.contains(ReferralRule.suddenDeaths);
}

// Guards, not parameters: past them a file would in effect switch a rule off.
// The 0.5 is the system design's own limit, so a file can only be stricter.
const _maxSuddenDeaths = 10, _maxIllnessP = 0.5;

// A value on a limit must not miss it by a rounding error.
const _eps = 1e-9;

/// The "referral" section of actions_v*.json.
class ReferralParams {
  const ReferralParams._(this.suddenDeathsAtLeast, this.illnessPAtLeast);

  factory ReferralParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'sudden_deaths_at_least': {
            'n': final int n,
            'source': final String deathsSource,
          },
          'illness_p_at_least': {
            'p': final num p,
            'source': final String pSource,
          },
        }
        when json.length == 2 &&
            n >= 1 &&
            n <= _maxSuddenDeaths &&
            p > 0 &&
            p <= _maxIllnessP &&
            deathsSource.trim().isNotEmpty &&
            pSource.trim().isNotEmpty) {
      return ReferralParams._(n, p.toDouble());
    }
    throw const FormatException(
      'actions: referral needs sudden deaths 1..$_maxSuddenDeaths and an '
      'illness limit up to $_maxIllnessP, each with a "source"',
    );
  }

  final int suddenDeathsAtLeast;
  final double illnessPAtLeast;

  /// Whether one day's death count is at the sudden-deaths limit. Unknown (null)
  /// is not. The gate and the entry form read the limit through this.
  bool isSuddenDeaths(int? deaths) =>
      deaths != null && deaths >= suddenDeathsAtLeast;
}

ReferralResult checkReferral(ReferralParams params, ReferralFacts facts) {
  final fired = <ReferralRule>{}, unchecked = <ReferralRule>{};
  // [met] is null when it cannot be told.
  void rule(ReferralRule id, bool? met) {
    if (met == null) unchecked.add(id);
    if (met == true) fired.add(id);
  }

  final deaths = facts.dailyDeaths.toList();
  rule(
    ReferralRule.suddenDeaths,
    // One known day at the limit is enough, whatever the other days miss.
    deaths.any(params.isSuddenDeaths)
        ? true
        : deaths.isEmpty || deaths.contains(null)
        ? null
        : false,
  );
  rule(ReferralRule.nerveSigns, facts.nerveSigns);
  rule(ReferralRule.illnessLikely, switch (facts.pIllness) {
    null => null,
    final p => p >= params.illnessPAtLeast - _eps,
  });
  rule(
    ReferralRule.bleedingOrBreathing,
    facts.bleedingSigns == true || facts.breathingSigns == true
        ? true
        : facts.bleedingSigns == null || facts.breathingSigns == null
        ? null
        : false,
  );
  rule(ReferralRule.asksForTreatment, facts.asksForTreatment);
  return (fired: fired, unchecked: unchecked);
}
