// R2 follow-up question (K-02): when the cause is unclear, score every sign the
// farmer can be asked about by value of information, in rupiah:
//
//   VoI(E_j) = sum_v P(E_j = v | e) max_a EU(a | e, E_j = v) - max_a EU(a | e)
//
// The K3 rules are applied to the evidence of each branch, so that "yes, the
// feed changed suddenly" opens A3. The referral restriction is not: it would
// make a question worth less because its answer may reveal illness. The real
// answer goes through the R4 gate like any other evidence.
//
// The question texts are in the ARB.

import 'dart:math';

import '../record_types.dart';
import 'bn.dart';
import 'catalog.dart';
import 'rules.dart';
import 'utility.dart';

/// The signs with a question, in the order of the system design, which also
/// settles a tie. E8 (a photo) joins in Phase 4.
const askableEvidence = [
  EvidenceId.e9,
  EvidenceId.e7,
  EvidenceId.e4,
  EvidenceId.e6,
  EvidenceId.e3,
];

/// The pick-list answers; the texts are in the ARB.
enum QuestionAnswer implements Coded {
  feedNotChanged('feed_not_changed'),
  feedChangedSuddenly('feed_changed_suddenly'),
  feedChangedGradually('feed_changed_gradually'),
  symptomsPresent('symptoms_present'),
  symptomsAbsent('symptoms_absent'),
  ateAsUsual('ate_as_usual'),
  ateLess('ate_less'),
  ateMore('ate_more'),
  yes('yes'),
  no('no'),
  unknown('unknown');

  const QuestionAnswer(this.code);

  @override
  final String code;
}

/// What each answer says about its sign: true abnormal, false normal, null
/// still unobserved. E3 has no pick list: its answer is the day's count of
/// cracked eggs, saved to the record, and P1 judges it from there.
const questionAnswers = <EvidenceId, Map<QuestionAnswer, bool?>>{
  // Was the feed changed? Only a sudden change is the sign.
  EvidenceId.e9: {
    QuestionAnswer.feedNotChanged: false,
    QuestionAnswer.feedChangedSuddenly: true,
    QuestionAnswer.feedChangedGradually: false,
    QuestionAnswer.unknown: null,
  },
  EvidenceId.e7: {
    QuestionAnswer.symptomsPresent: true,
    QuestionAnswer.symptomsAbsent: false,
    QuestionAnswer.unknown: null,
  },
  // How did they eat? Off in either direction is the sign.
  EvidenceId.e4: {
    QuestionAnswer.ateAsUsual: false,
    QuestionAnswer.ateLess: true,
    QuestionAnswer.ateMore: true,
    QuestionAnswer.unknown: null,
  },
  EvidenceId.e6: {
    QuestionAnswer.yes: true,
    QuestionAnswer.no: false,
    QuestionAnswer.unknown: null,
  },
};

/// [ask] is the one question to put this turn, or null. [voiRp] holds the value
/// of every question that was scored, for the audit log; empty when none was.
typedef QuestionChoice = ({EvidenceId? ask, Map<EvidenceId, double> voiRp});

const QuestionChoice _noQuestion = (ask: null, voiRp: {});

const _eps = 1e-9;
// Rounding noise of a question worth nothing must not beat a κ of 0.
const _epsRp = 1e-6;

/// True when the top cause is unclear (K-02).
bool isUnclear(UtilityParams params, Map<Cause, double> causes) {
  final sorted = causes.values.toList()..sort((a, b) => b.compareTo(a));
  return sorted[0] < params.askTopBelow - _eps ||
      sorted[0] - sorted[1] <= params.askGapAtMost + _eps;
}

/// At most one question for this turn.
///
/// A sign is a candidate only while unobserved and not yet in [asked], the
/// questions already put in this case, answered or not. E4 also needs feed
/// unrecorded for [feedDaysUnrecorded] days up to today, and E3 that today's
/// cracked count would decide it ([crackCountWouldDecideE3] in P1).
///
/// No question for a referred case, and none without an egg price, the feed
/// price if the parameters need it (0 is not set) and a live count: its value
/// in rupiah cannot be told.
QuestionChoice chooseQuestion({
  required BnParams bn,
  required ActionCatalog catalog,
  required UtilityParams params,
  required Observations observed,
  required int? ageWk,
  required int? liveBirds,
  required int? eggPriceRp,
  int? feedPriceRp,
  required bool referred,
  required int feedDaysUnrecorded,
  required bool crackCountDecidesE3,
  Set<EvidenceId> asked = const {},
}) {
  if (referred ||
      liveBirds == null ||
      eggPriceRp == null ||
      eggPriceRp == 0 ||
      params.needsFeedPrice && (feedPriceRp == null || feedPriceRp == 0)) {
    return _noQuestion;
  }
  if (asked.length >= params.maxQuestionsPerCase) return _noQuestion;
  final age = bn.ageBandOf(ageWk);
  final now = inferCauses(bn, observed, age);
  if (!isUnclear(params, now.causes)) return _noQuestion;

  double best(Observations evidence, Map<Cause, double> causes) {
    final ruled = applyRules(
      catalog,
      suddenFeedChange: evidence[EvidenceId.e9],
      ageWk: ageWk,
      referred: false,
    );
    // The true maximum: the ranking's order only tells values apart to the
    // rupiah.
    return ruled.allowed
        .map(
          (a) => expectedUtility(
            params,
            a.id,
            causes,
            liveBirds: liveBirds,
            eggPriceRp: eggPriceRp,
            feedPriceRp: feedPriceRp,
          ),
        )
        .reduce(max);
  }

  final current = best(observed, now.causes);
  final scores = <EvidenceId, double>{};
  for (final e in askableEvidence) {
    if (observed.containsKey(e) || asked.contains(e)) continue;
    if (e == EvidenceId.e4 && feedDaysUnrecorded < params.feedUnrecordedDays) {
      continue;
    }
    if (e == EvidenceId.e3 && !crackCountDecidesE3) continue;
    var expected = 0.0;
    for (final answer in [false, true]) {
      final evidence = {...observed, e: answer};
      final then = inferCauses(bn, evidence, age);
      expected += then.pEvidence / now.pEvidence * best(evidence, then.causes);
    }
    scores[e] = expected - current;
  }

  EvidenceId? ask;
  for (final MapEntry(key: e, value: voi) in scores.entries) {
    // Whole rupiah, as in the ranking: the first of equals stays.
    if (voi > params.kappaRp + _epsRp &&
        (ask == null || voi.round() > scores[ask]!.round())) {
      ask = e;
    }
  }
  return (ask: ask, voiRp: scores);
}
