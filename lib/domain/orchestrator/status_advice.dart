// R3 P1 kandang (D-6): the one sentence of advice under a status card. It only
// repeats what a stored result already says; it never works out a cause.
import '../reasoning/bn.dart';
import '../reasoning/utility.dart';
import '../record_types.dart';
import 'case_pipeline.dart';
import 'facts_packet.dart' show leadingCause;

enum StatusAdviceKind { suspectedCause, causeUnclear, nothingToTry, watch }

typedef StatusAdvice = ({StatusAdviceKind kind, Cause? cause});

/// [leading] is the stored result of the cohort's leading open case that does
/// not send to the vet; null when there is none or it could not be judged.
/// Waspada only says to watch the next days' records, with no number. Null is
/// returned for no sentence: a card without a status says none.
StatusAdvice? statusAdvice({
  required CohortStatus? status,
  CaseAssessment? leading,
}) {
  switch (status) {
    case CohortStatus.normal:
      return (kind: StatusAdviceKind.nothingToTry, cause: null);
    case CohortStatus.turun:
      if (leading == null || leading.notRanked == NotRanked.referred) {
        return null;
      }
      if (leading.confidence == Confidence.rendah) {
        return (kind: StatusAdviceKind.causeUnclear, cause: null);
      }
      return (
        kind: StatusAdviceKind.suspectedCause,
        cause: leadingCause(leading),
      );
    case CohortStatus.waspada:
      return (kind: StatusAdviceKind.watch, cause: null);
    case null:
      return null;
  }
}
