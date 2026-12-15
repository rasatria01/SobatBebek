// K4, K-05 (T5-01): changes proposed from outcomes.
//
// The counts of K4 say how often an action helped when a cause was likely. When
// a pair of action and cause has at least min_cases checked cases, the chance
// the counts point to is turned back into the points delta_h started from
// (the inverse of priorCounts), and a change toward it is proposed:
//
//   m = (alpha0 + sum pi y) / (strength + sum pi)    alpha0 from the shipped delta_h
//
// where the sums run over the cases shown to the farmer (the likely ones), so
// the number on screen is the evidence behind the proposal.
//   target = even_odds_delta_h m / (1 - m)
//
// The prior is the shipped value, so the evidence is the farm's outcomes alone,
// whichever value is in use. A proposal moves the value in use toward the target
// by at most max_step_points, never farther than max_total_points from the
// shipped value over all approvals, and only if the difference is at least
// min_change_points. Only the paths of ProposalParams.tunable can be proposed.
// Nothing here changes a number: the farmer approves each proposal on its own.
//
// A pair is not proposed again after the farmer approved, declined or took back
// a proposal for it until reshow_after_cases more cases back it.

import 'bn.dart';
import 'catalog.dart';
import 'learning.dart';
import 'proposal_params.dart';

/// A closed outcome that K4 counted: the action tried, the chance of each cause
/// at the decision, and whether the cohort recovered.
typedef CountedOutcome = ({
  ActionId action,
  Map<Cause, double> causes,
  bool recovered,
});

/// One suggested change of a delta_h.
class Proposal {
  const Proposal({
    required this.path,
    required this.action,
    required this.cause,
    required this.current,
    required this.proposed,
    required this.capped,
    this.atLimit = false,
    required this.cases,
    required this.recovered,
  });

  /// Dotted path in the utility file, such as delta_h.a1.c1.
  final String path;
  final ActionId action;
  final Cause cause;

  /// The value in use, in HDP points.
  final double current;

  /// The suggested value, one decimal, at most max_step_points from [current].
  final double proposed;

  /// Whether the counts point further than [proposed].
  final bool capped;

  /// The value is at the farthest it may be from its shipped one, and the counts
  /// point further: [proposed] equals [current] and nothing can be approved.
  final bool atLimit;

  /// Checked cases in which the cause was likely, and how many of them
  /// recovered: what the farmer is told.
  final int cases;
  final int recovered;
}

/// The proposals the counts support, in the order of [ProposalParams.tunable].
///
/// [shipped] and [current] are the delta_h values by path in the newest shipped
/// utility file and in the one in use; a path missing from either is skipped.
/// [reviewedAt] is the number of cases a pair had when it was last approved,
/// declined or taken back.
List<Proposal> proposeChanges({
  required ProposalParams params,
  required LearningParams learning,
  required List<CountedOutcome> outcomes,
  required Map<String, num> shipped,
  required Map<String, num> current,
  Map<String, int> reviewedAt = const {},
}) {
  const epsilon = 1e-9;
  final found = <Proposal>[];
  for (final path in params.tunable) {
    final pair = proposablePair(path);
    final start = shipped[path], now = current[path];
    if (pair == null || start == null || now == null) continue;

    final likely = likelyCases(outcomes, pair, params);
    final cases = likely.length;
    final review = reviewedAt[path];
    if (cases < params.minCases ||
        review != null && cases < review + params.reshowAfterCases) {
      continue;
    }

    var counts = priorCounts(learning, start.toDouble());
    for (final o in likely) {
      counts = addOutcome(
        counts,
        (o.causes[pair.cause] ?? 0).clamp(0.0, 1.0),
        recovered: o.recovered,
      );
    }
    final chance = counts.alpha / (counts.alpha + counts.beta);
    final target = (learning.evenOddsDeltaH * chance / (1 - chance)).clamp(
      0.0,
      100.0,
    );
    final reach = (
      low: (start - params.maxTotalPoints).clamp(0.0, 100.0),
      high: (start + params.maxTotalPoints).clamp(0.0, 100.0),
    );
    final bounded = target.clamp(reach.low, reach.high);
    final gap = bounded - now;
    final beyond = (target - bounded).abs() > epsilon;
    if (gap.abs() < params.minChangePoints - epsilon) {
      // The counts point past the farthest value: say so, offer nothing.
      if (beyond) {
        found.add(
          Proposal(
            path: path,
            action: pair.action,
            cause: pair.cause,
            current: now.toDouble(),
            proposed: now.toDouble(),
            capped: true,
            atLimit: true,
            cases: cases,
            recovered: _recovered(likely),
          ),
        );
      }
      continue;
    }

    final step = gap.abs() < params.maxStepPoints
        ? gap.abs()
        : params.maxStepPoints;
    final proposed = _tenth(now + (gap < 0 ? -step : step));
    if ((proposed - now).abs() < epsilon) continue;
    found.add(
      Proposal(
        path: path,
        action: pair.action,
        cause: pair.cause,
        current: now.toDouble(),
        proposed: proposed,
        capped: beyond || gap.abs() > params.maxStepPoints + epsilon,
        cases: cases,
        recovered: _recovered(likely),
      ),
    );
  }
  return found;
}

/// The outcomes of the pair's action in which its cause was likely: the cases
/// the farmer is told about.
List<CountedOutcome> likelyCases(
  List<CountedOutcome> outcomes,
  ({ActionId action, Cause cause}) pair,
  ProposalParams params,
) => [
  for (final o in outcomes)
    if (o.action == pair.action &&
        (o.causes[pair.cause] ?? 0) >= params.likelyFrom)
      o,
];

int _recovered(List<CountedOutcome> cases) =>
    cases.where((o) => o.recovered).length;

double _tenth(double value) => (value * 10).roundToDouble() / 10;
