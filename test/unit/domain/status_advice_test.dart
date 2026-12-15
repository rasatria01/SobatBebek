// R3 P1 kandang (D-6): the sentence under a status card comes from a stored
// result or from the status; nothing else.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/orchestrator/status_advice.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/utility.dart';
import 'package:sobat_bebek/domain/record_types.dart';

void main() {
  CaseAssessment assessment({
    Confidence? confidence = Confidence.sedang,
    NotRanked? notRanked,
  }) => (
    observed: const {},
    ageBand: null,
    causes: {
      Cause.c1: 0.1,
      Cause.c2: 0.6,
      Cause.c3: 0.1,
      Cause.c4: 0.1,
      Cause.c5: 0.1,
    },
    pEvidence: 0.5,
    contributions: const {},
    referral: (fired: const {}, unchecked: const {}),
    blocked: const {},
    ranking: const [],
    notRanked: notRanked,
    euGap: null,
    confidence: confidence,
    question: null,
    voiRp: const {},
    status: CaseStatus.recommended,
  );

  test('R3 D-6 Turun names the leading cause of the case', () {
    final advice = statusAdvice(
      status: CohortStatus.turun,
      leading: assessment(),
    )!;
    expect(
      (advice.kind, advice.cause),
      (StatusAdviceKind.suspectedCause, Cause.c2),
    );
  });

  test('R3 D-6 a low confidence names no cause', () {
    final advice = statusAdvice(
      status: CohortStatus.turun,
      leading: assessment(confidence: Confidence.rendah),
    )!;
    expect((advice.kind, advice.cause), (StatusAdviceKind.causeUnclear, null));
  });

  test('R3 D-6 no sentence without a judged case, or for a referral', () {
    expect(statusAdvice(status: CohortStatus.turun), isNull);
    expect(
      statusAdvice(
        status: CohortStatus.turun,
        leading: assessment(notRanked: NotRanked.referred),
      ),
      isNull,
    );
  });

  test('R3 D-6 Normal says nothing is to be tried', () {
    expect(
      statusAdvice(status: CohortStatus.normal)!.kind,
      StatusAdviceKind.nothingToTry,
    );
  });

  test('R3 D-6 Waspada only says to watch the coming days, no cause', () {
    final advice = statusAdvice(
      status: CohortStatus.waspada,
      leading: assessment(),
    )!;
    expect((advice.kind, advice.cause), (StatusAdviceKind.watch, null));
  });

  test('R3 D-6 no status has no sentence', () {
    expect(statusAdvice(status: null), isNull);
  });
}
