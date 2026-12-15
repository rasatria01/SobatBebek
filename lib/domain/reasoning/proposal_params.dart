// K4, K-05 (T5-01): the limits of changes proposed from outcomes, and the list
// of numbers that may be proposed at all.
//
// The list is a safety list. Whatever a file says, a path is refused here unless
// it is a delta_h of an action other than A4 (the vet) and a cause other than C4
// (illness): no limit of a red flag, referral, blocklist, prompt or model is a
// delta_h, and a case of illness belongs to a vet, not to a farm's own counts.

import 'bn.dart';
import 'catalog.dart';

// Guards against a slipped digit.
const _maxCases = 1000, _maxPoints = 10;

/// The paths a proposal may name, whatever any file lists: the gains of A1 to A3
/// for C1, C2, C3 and C5. A4 (the vet), A5 (culling), A6 (waiting) and C4
/// (illness) are not in it.
final _path = RegExp(r'^delta_h\.(a[1-3])\.(c[1235])$');

/// The action and cause of a path that may be proposed; null for any other.
({ActionId action, Cause cause})? proposablePair(String path) {
  final match = _path.firstMatch(path);
  if (match == null) return null;
  final action = ActionId.values.firstWhere((a) => a.code == match[1]);
  final cause = Cause.values.firstWhere((c) => c.code == match[2]);
  return (action: action, cause: cause);
}

/// The "proposals" section of learning_v2.json.
class ProposalParams {
  const ProposalParams._({
    required this.minCases,
    required this.likelyFrom,
    required this.minChangePoints,
    required this.maxStepPoints,
    required this.maxTotalPoints,
    required this.reshowAfterCases,
    required this.tunable,
  });

  /// Throws FormatException unless every value is there with a "source", is in
  /// range, and every listed path may be proposed.
  factory ProposalParams.fromJson(Map<String, dynamic> json) {
    const keys = {
      'min_cases',
      'likely_from',
      'min_change_points',
      'max_step_points',
      'max_total_points',
      'reshow_after_cases',
      'tunable',
    };
    if (json.keys.toSet().difference(keys).isNotEmpty) {
      throw const FormatException('proposals: unknown key');
    }
    Object value(String key) {
      if (json[key] case {'v': final Object v, 'source': final String source}
          when source.trim().isNotEmpty) {
        return v;
      }
      throw FormatException('proposals: $key needs "v" and a "source"');
    }

    final cases = value('min_cases');
    final reshow = value('reshow_after_cases');
    final likely = value('likely_from');
    final change = value('min_change_points');
    final step = value('max_step_points');
    final total = value('max_total_points');
    final paths = value('tunable');
    if (cases is! int ||
        reshow is! int ||
        likely is! num ||
        change is! num ||
        step is! num ||
        total is! num ||
        paths is! List ||
        cases < 1 ||
        cases > _maxCases ||
        reshow < 1 ||
        reshow > _maxCases ||
        !(likely > 0 && likely <= 1) ||
        !(change > 0 && change <= _maxPoints) ||
        !(step >= change && step <= _maxPoints) ||
        !(total >= step && total <= _maxPoints)) {
      throw const FormatException('proposals: a value is out of range');
    }
    final listed = <String>[];
    for (final path in paths) {
      if (path is! String ||
          proposablePair(path) == null ||
          listed.contains(path)) {
        throw FormatException('proposals: $path cannot be proposed');
      }
      listed.add(path);
    }
    return ProposalParams._(
      minCases: cases,
      likelyFrom: likely.toDouble(),
      minChangePoints: change.toDouble(),
      maxStepPoints: step.toDouble(),
      maxTotalPoints: total.toDouble(),
      reshowAfterCases: reshow,
      tunable: List.unmodifiable(listed),
    );
  }

  /// Checked outcomes of a pair needed before a change is proposed.
  final int minCases;

  /// The chance a cause needs at the decision for the case to count for it.
  final double likelyFrom;

  /// The least difference, in delta_h points, from the value in use.
  final double minChangePoints;

  /// The most one approval moves a value, in points.
  final double maxStepPoints;

  /// The most a value may be from its shipped one, over all approvals.
  final double maxTotalPoints;

  /// More cases a pair needs after it was approved, declined or taken back.
  final int reshowAfterCases;

  /// The delta_h paths that may be proposed.
  final List<String> tunable;
}
