// K4 learning from outcomes (O-05): what a check of a decision found, and the
// Beta counts per action and cause it adds to.
//
//   alpha(a,i) += pi_i y
//   beta(a,i)  += pi_i (1 - y)
//
// y is 1 if the cohort recovered, pi the posterior at decision time. A count
// starts from the elicited delta_h with a strength of prior_strength cases:
//
//   share = dh / (dh + even_odds_delta_h)
//   alpha = prior_strength share, beta = prior_strength (1 - share)
//
// The counts change no number by themselves. T5-01 (proposals.dart) may propose
// a new delta_h from them, which only the farmer's approval makes real. An
// unknown outcome adds nothing.

import '../orchestrator/planner.dart';
import 'proposal_params.dart';

// Guards against a slipped digit.
const _maxStrength = 1000, _maxWaitDays = 30;

/// learning_v*.json.
class LearningParams {
  const LearningParams._(
    this.priorStrength,
    this.evenOddsDeltaH,
    this.outcomeWaitDays,
    this.proposals,
  );

  factory LearningParams.fromJson(Map<String, dynamic> json) {
    num value(String key) {
      if (json[key] case {'v': final num v, 'source': final String source}
          when source.trim().isNotEmpty) {
        return v;
      }
      throw FormatException('learning: $key needs "v" and a "source"');
    }

    final strength = value('prior_strength');
    final even = value('even_odds_delta_h');
    final wait = value('outcome_wait_days');
    if (!(strength > 0 && strength <= _maxStrength) ||
        !(even > 0 && even <= 100) ||
        wait is! int ||
        wait < 0 ||
        wait > _maxWaitDays) {
      throw const FormatException('learning: a value is out of range');
    }
    final proposals = switch (json['proposals']) {
      null => null,
      final Map<String, dynamic> section => ProposalParams.fromJson(section),
      _ => throw const FormatException('learning: proposals is not an object'),
    };
    return LearningParams._(
      strength.toDouble(),
      even.toDouble(),
      wait,
      proposals,
    );
  }

  final double priorStrength;

  /// The delta_h, in HDP points, whose count starts at an even chance.
  final double evenOddsDeltaH;

  /// Days after its check day that a check waits for missing records.
  final int outcomeWaitDays;

  /// T5-01; null in version 1, which proposes nothing.
  final ProposalParams? proposals;
}

typedef BetaCounts = ({double alpha, double beta});

/// The counts of a pair before any outcome; [deltaH] is 0 for a pair the
/// utility parameters do not list.
BetaCounts priorCounts(LearningParams params, double deltaH) {
  final share = deltaH / (deltaH + params.evenOddsDeltaH);
  final alpha = params.priorStrength * share;
  return (alpha: alpha, beta: params.priorStrength - alpha);
}

/// [counts] after one closed outcome of a cause that had probability [pi].
BetaCounts addOutcome(BetaCounts counts, double pi, {required bool recovered}) {
  if (!(pi >= 0 && pi <= 1)) throw ArgumentError.value(pi, 'pi');
  return (
    alpha: counts.alpha + (recovered ? pi : 0),
    beta: counts.beta + (recovered ? 0 : pi),
  );
}

/// The indicators of one day, as far as a check reads them.
typedef CheckDay = ({double? hdp, double? hdp7, double? residual});

/// A day without any.
const CheckDay noDay = (hdp: null, hdp7: null, residual: null);

/// What a check found. Null is unknown.
typedef OutcomeValues = ({
  double? hdp7Before,
  double? hdp7After,
  double? residualDelta,
  bool? recovered,
});

/// Whether the records of a check are there: both 7-day figures and the eggs of
/// the check day itself.
bool hasCheckRecords(CheckDay before, CheckDay after) =>
    before.hdp7 != null && after.hdp7 != null && after.hdp != null;

/// The result of the check of [date], or null while it waits: until its day is
/// over, then up to [waitDays] more for records. After that it is kept with what
/// is known. [successPoints] is given for the last check only, which alone says
/// whether the cohort recovered.
OutcomeValues? checkOutcome({
  required CheckDay before,
  required CheckDay after,
  required DateTime date,
  required DateTime today,
  required int waitDays,
  double? successPoints,
}) {
  if (!today.isAfter(date) ||
      !hasCheckRecords(before, after) &&
          !today.isAfter(date.add(Duration(days: waitDays)))) {
    return null;
  }
  return measure(before, after, successPoints: successPoints);
}

/// The figures of a check from what is there.
OutcomeValues measure(
  CheckDay before,
  CheckDay after, {
  double? successPoints,
}) {
  final from = before.residual, to = after.residual;
  return (
    hdp7Before: before.hdp7,
    hdp7After: after.hdp7,
    residualDelta: from == null || to == null ? null : to - from,
    recovered: successPoints == null
        ? null
        : planSucceeded(from, to, successPoints),
  );
}
