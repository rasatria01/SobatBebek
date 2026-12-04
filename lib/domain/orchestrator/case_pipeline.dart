// R3 case assessment: K1 posterior, K3 rules, R4 referral gate, R2 ranking and
// the K-02 follow-up question, from the stored evidence and inputs alone. The
// same inputs under the same parameter versions give the same result.
//
// Red-flag signs and a request for treatment never enter the network: they are
// [ReportedSigns] and go to the gate. Null is not asked, never "no".

import 'dart:math';

import '../evidence/evidence.dart';
import '../reasoning/bn.dart';
import '../reasoning/catalog.dart';
import '../reasoning/referral.dart';
import '../reasoning/rules.dart';
import '../reasoning/utility.dart';
import '../reasoning/voi.dart';
import '../record_types.dart';

/// The version of the way a case is judged and stored. Raise it with any change
/// that could judge the same inputs differently: a stored result of an older one
/// is read as it is, not replayed.
///
/// Extra feed in the utility parameters (feed price input) left it at 1: no
/// stored result can name parameters that have it.
const caseEngineVersion = 1;

/// Recommendations kept per case when the actions are ranked.
const _top = 3;

typedef ReportedSigns = ({
  bool? nerve,
  bool? bleeding,
  bool? breathing,
  bool? asksForTreatment,
});

const ReportedSigns noSigns = (
  nerve: null,
  bleeding: null,
  breathing: null,
  asksForTreatment: null,
);

/// A sign once reported stays reported; a later null changes nothing.
ReportedSigns mergeSigns(ReportedSigns old, ReportedSigns now) {
  bool? merge(bool? a, bool? b) => a == true ? true : b ?? a;
  return (
    nerve: merge(old.nerve, now.nerve),
    bleeding: merge(old.bleeding, now.bleeding),
    breathing: merge(old.breathing, now.breathing),
    asksForTreatment: merge(old.asksForTreatment, now.asksForTreatment),
  );
}

Map<String, Object?> signsJson(ReportedSigns signs) => {
  'nerve': signs.nerve,
  'bleeding': signs.bleeding,
  'breathing': signs.breathing,
  'asks_for_treatment': signs.asksForTreatment,
};

ReportedSigns signsFromJson(Object? json) {
  if (json case {
    'nerve': final bool? nerve,
    'bleeding': final bool? bleeding,
    'breathing': final bool? breathing,
    'asks_for_treatment': final bool? asks,
  }) {
    return (
      nerve: nerve,
      bleeding: bleeding,
      breathing: breathing,
      asksForTreatment: asks,
    );
  }
  throw const FormatException('case: bad stored signs');
}

/// A follow-up question that was answered. [abnormal] is what the pick says
/// about the sign, null if still unobserved.
typedef FollowUp = ({
  EvidenceId evidence,
  QuestionAnswer answer,
  bool? abnormal,
});

/// Everything besides the evidence and the parameters that decides a result.
class CaseInputs {
  const CaseInputs({
    required this.startDate,
    required this.cohortName,
    required this.ageWk,
    required this.liveBirds,
    required this.eggPriceRp,
    this.feedPriceRp,
    required this.deathsFrom,
    required this.dailyDeaths,
    required this.feedDaysUnrecorded,
    this.signs = noSigns,
    this.answers = const [],
  });

  factory CaseInputs.fromJson(Object? json) {
    if (json case {
      'start_date': final String start,
      'cohort': final String cohort,
      'age_wk': final int? age,
      'live_birds': final int? live,
      'egg_price_rp': final int? price,
      'deaths_from': final String from,
      'daily_deaths': final List<dynamic> deaths,
      'feed_days_unrecorded': final int feedDays,
      'signs': final Map<String, dynamic> signs,
      'answers': final List<dynamic> answers,
    }) {
      // Absent in cases stored before there was a feed price.
      final feedPrice = json['feed_price_rp'];
      if (feedPrice is! int?) {
        throw const FormatException('case: bad stored inputs');
      }
      return CaseInputs(
        startDate: DateTime.parse('${start}T00:00:00Z'),
        cohortName: cohort,
        ageWk: age,
        liveBirds: live,
        eggPriceRp: price,
        feedPriceRp: feedPrice,
        deathsFrom: DateTime.parse('${from}T00:00:00Z'),
        dailyDeaths: deaths.cast<int?>().toList(),
        feedDaysUnrecorded: feedDays,
        signs: signsFromJson(signs),
        answers: [for (final a in answers) _followUp(a)],
      );
    }
    throw const FormatException('case: bad stored inputs');
  }

  /// The day the advice was first given; plans start from it.
  final DateTime startDate;
  final String cohortName;
  final int? ageWk;
  final int? liveBirds;
  final int? eggPriceRp;

  /// Rupiah per kg.
  final int? feedPriceRp;

  /// Deaths of each day the gate reads, one a day from [deathsFrom] on; null
  /// for a day without the figure, a day still to come included.
  final DateTime deathsFrom;
  final List<int?> dailyDeaths;
  final int feedDaysUnrecorded;
  final ReportedSigns signs;
  final List<FollowUp> answers;

  CaseInputs copyWith({
    int? eggPriceRp,
    int? feedPriceRp,
    List<int?>? dailyDeaths,
    ReportedSigns? signs,
    List<FollowUp>? answers,
  }) => CaseInputs(
    startDate: startDate,
    cohortName: cohortName,
    ageWk: ageWk,
    liveBirds: liveBirds,
    eggPriceRp: eggPriceRp ?? this.eggPriceRp,
    feedPriceRp: feedPriceRp ?? this.feedPriceRp,
    deathsFrom: deathsFrom,
    dailyDeaths: dailyDeaths ?? this.dailyDeaths,
    feedDaysUnrecorded: feedDaysUnrecorded,
    signs: signs ?? this.signs,
    answers: answers ?? this.answers,
  );

  Map<String, Object?> toJson() => {
    'start_date': startDate.toIso8601String().substring(0, 10),
    'cohort': cohortName,
    'age_wk': ageWk,
    'live_birds': liveBirds,
    'egg_price_rp': eggPriceRp,
    // Left out when unknown, so that an older case is written back unchanged.
    'feed_price_rp': ?feedPriceRp,
    'deaths_from': deathsFrom.toIso8601String().substring(0, 10),
    'daily_deaths': dailyDeaths,
    'feed_days_unrecorded': feedDaysUnrecorded,
    'signs': signsJson(signs),
    'answers': [
      for (final a in answers)
        {
          'evidence': a.evidence.code,
          'answer': a.answer.code,
          'abnormal': a.abnormal,
        },
    ],
  };
}

FollowUp _followUp(Object? json) {
  if (json case {
    'evidence': final String evidence,
    'answer': final String answer,
    'abnormal': final bool? abnormal,
  }) {
    return (
      evidence: _coded(EvidenceId.values, evidence),
      answer: _coded(QuestionAnswer.values, answer),
      abnormal: abnormal,
    );
  }
  throw const FormatException('case: bad stored answer');
}

T _coded<T extends Coded>(List<T> values, String code) => values.firstWhere(
  (v) => v.code == code,
  orElse: () => throw const FormatException('case: unknown code'),
);

/// The stored form of an evidence set.
Map<String, Object?> evidenceJson(EvidenceSet e) => {
  for (final (id, value) in [
    (EvidenceId.e1, e.e1),
    (EvidenceId.e2, e.e2),
    (EvidenceId.e3, e.e3),
    (EvidenceId.e4, e.e4),
    (EvidenceId.e5, e.e5),
    (EvidenceId.e6, e.e6),
    (EvidenceId.e7, e.e7),
    (EvidenceId.e8, e.e8),
    (EvidenceId.e9, e.e9),
  ])
    id.code: {'abnormal': value.abnormal, 'inputs': value.inputs},
};

/// Every sign of a stored evidence set, with the values that set it.
Map<EvidenceId, Evidence> evidenceFromJson(Object? json) {
  if (json is! Map<String, dynamic> ||
      json.length != EvidenceId.values.length) {
    throw const FormatException('case: bad stored evidence');
  }
  return {
    for (final id in EvidenceId.values)
      id: switch (json[id.code]) {
        {
          'abnormal': final bool? abnormal,
          'inputs': final Map<String, dynamic> inputs,
        } =>
          (abnormal: abnormal, inputs: inputs),
        _ => throw const FormatException('case: bad stored evidence'),
      },
  };
}

/// What the network sees: the evidence, plus what the farmer answered.
Observations caseObservations(
  Map<EvidenceId, Evidence> evidence,
  Iterable<FollowUp> answers,
) => {
  for (final MapEntry(:key, :value) in evidence.entries) key: ?value.abnormal,
  for (final a in answers) a.evidence: ?a.abnormal,
};

typedef CaseAssessment = ({
  Observations observed,
  AgeBand? ageBand,
  Map<Cause, double> causes,
  double pEvidence,
  Map<EvidenceId, Map<Cause, double>> contributions,
  ReferralResult referral,
  Map<ActionId, ActionRule> blocked,

  /// Best first; in catalog order with a null eu when [notRanked] is set.
  List<({ActionId action, double? eu})> ranking,
  NotRanked? notRanked,
  double? euGap,
  Confidence? confidence, // null only for a referral without utility params
  EvidenceId? question,
  Map<EvidenceId, double> voiRp,
  CaseStatus status,
});

/// The shipped values that stand behind edited ones (K-03).
typedef ShippedValues = ({BnParams bn, UtilityParams? utility});

/// BN, then rules and the referral gate, then ranking and at most one question.
///
/// With [shipped], given when [bn] or [utility] were edited on the phone, an
/// edit cannot loosen R4: the gate reads the higher P(C4) of the two networks,
/// and the question, which can bring out signs of illness, is chosen with the
/// shipped values. Causes, contributions and ranking use the edited ones.
///
/// The gate needs no [utility]: without it a referred case is still referred,
/// and any other cannot be assessed (null).
CaseAssessment? assessCase({
  required BnParams bn,
  required ActionCatalog catalog,
  required UtilityParams? utility,
  required Map<EvidenceId, Evidence> evidence,
  required CaseInputs inputs,
  ShippedValues? shipped,
}) {
  final observed = caseObservations(evidence, inputs.answers);
  final age = bn.ageBandOf(inputs.ageWk);
  final posterior = inferCauses(bn, observed, age);
  final referral = checkReferral(catalog.referral, (
    dailyDeaths: inputs.dailyDeaths,
    pIllness: shipped == null
        ? posterior.causes[Cause.c4]
        : max(
            posterior.causes[Cause.c4]!,
            inferCauses(shipped.bn, observed, age).causes[Cause.c4]!,
          ),
    nerveSigns: inputs.signs.nerve,
    bleedingSigns: inputs.signs.bleeding,
    breathingSigns: inputs.signs.breathing,
    asksForTreatment: inputs.signs.asksForTreatment,
  ));
  if (utility == null && !referral.referred) return null;
  final ruled = applyRules(
    catalog,
    suddenFeedChange: observed[EvidenceId.e9],
    ageWk: inputs.ageWk,
    referred: referral.referred,
  );
  final ranking = utility == null
      ? null
      : rankActions(
          utility,
          ruled,
          posterior.causes,
          liveBirds: inputs.liveBirds,
          eggPriceRp: inputs.eggPriceRp,
          feedPriceRp: inputs.feedPriceRp,
        );
  final asking = shipped == null ? utility : shipped.utility;
  final choice = asking == null
      ? null
      : chooseQuestion(
          bn: shipped?.bn ?? bn,
          catalog: catalog,
          params: asking,
          observed: observed,
          ageWk: inputs.ageWk,
          liveBirds: inputs.liveBirds,
          eggPriceRp: inputs.eggPriceRp,
          feedPriceRp: inputs.feedPriceRp,
          referred: referral.referred,
          feedDaysUnrecorded: inputs.feedDaysUnrecorded,
          crackCountDecidesE3: false, // see CaseService.answer
          asked: {for (final a in inputs.answers) a.evidence},
        );
  return (
    observed: observed,
    ageBand: age,
    causes: posterior.causes,
    pEvidence: posterior.pEvidence,
    contributions: evidenceContributions(bn, observed, age),
    referral: referral,
    blocked: ruled.blocked,
    ranking: ranking == null
        ? [for (final a in ruled.allowed) (action: a.id, eu: null)]
        : [for (final r in ranking.actions) (action: r.action.id, eu: r.eu)],
    notRanked: ranking == null ? NotRanked.referred : ranking.notRanked,
    euGap: ranking?.euGap,
    confidence: ranking?.confidence,
    question: choice?.ask,
    voiRp: choice?.voiRp ?? const {},
    status: _statusOf(referral, choice?.ask),
  );
}

/// What is offered: the best three of a ranking. Without one there is no order
/// to cut by, so every allowed action stays.
List<({ActionId action, double? eu})> offeredActions(CaseAssessment a) =>
    a.notRanked == null ? a.ranking.take(_top).toList() : a.ranking;

/// The stored form of a result, for the audit log and to check a replay.
Map<String, Object?> assessmentJson(CaseAssessment a) => {
  'observed': {for (final e in EvidenceId.values) e.code: ?a.observed[e]},
  'age_band': a.ageBand?.code,
  'causes': _byCause(a.causes),
  'p_evidence': a.pEvidence,
  'contributions': {
    for (final e in EvidenceId.values)
      if (a.contributions[e] case final by?) e.code: _byCause(by),
  },
  'referral': {
    'fired': ruleCodes(a.referral.fired),
    'unchecked': ruleCodes(a.referral.unchecked),
  },
  'blocked': {
    for (final id in ActionId.values)
      if (a.blocked[id] case final rule?) id.code: rule.code,
  },
  'ranking': [
    for (final r in a.ranking) {'action': r.action.code, 'eu': r.eu},
  ],
  'not_ranked': a.notRanked?.code,
  'eu_gap': a.euGap,
  'confidence': a.confidence?.code,
  'question': a.question?.code,
  'voi_rp': {for (final e in EvidenceId.values) e.code: ?a.voiRp[e]},
};

/// A result read back as stored, without judging anything again.
CaseAssessment assessmentFromJson(Object? json) {
  Never bad() => throw const FormatException('case: bad stored result');
  Map<K, V> map<K extends Coded, V>(
    List<K> keys,
    Map<String, dynamic> from,
    V Function(Object? value) read,
  ) => {
    for (final MapEntry(:key, :value) in from.entries)
      _coded(keys, key): read(value),
  };
  double number(Object? v) => v is num ? v.toDouble() : bad();
  Map<Cause, double> causes(Object? v) =>
      v is Map<String, dynamic> && v.length == Cause.values.length
      ? map(Cause.values, v, number)
      : bad();
  Set<ReferralRule> rules(List<dynamic> codes) => {
    for (final c in codes) _coded(ReferralRule.values, c as String),
  };
  T? optional<T extends Coded>(List<T> values, String? code) =>
      code == null ? null : _coded(values, code);

  if (json case {
    'observed': final Map<String, dynamic> observed,
    'age_band': final String? age,
    'causes': final Map<String, dynamic> posterior,
    'p_evidence': final num pEvidence,
    'contributions': final Map<String, dynamic> contributions,
    'referral': {
      'fired': final List<dynamic> fired,
      'unchecked': final List<dynamic> unchecked,
    },
    'blocked': final Map<String, dynamic> blocked,
    'ranking': final List<dynamic> ranking,
    'not_ranked': final String? notRanked,
    'eu_gap': final num? gap,
    'confidence': final String? confidence,
    'question': final String? question,
    'voi_rp': final Map<String, dynamic> voi,
  }) {
    final referral = (fired: rules(fired), unchecked: rules(unchecked));
    final asked = optional(EvidenceId.values, question);
    return (
      observed: map(EvidenceId.values, observed, (v) => v is bool ? v : bad()),
      ageBand: optional(AgeBand.values, age),
      causes: causes(posterior),
      pEvidence: pEvidence.toDouble(),
      contributions: map(EvidenceId.values, contributions, causes),
      referral: referral,
      blocked: map(
        ActionId.values,
        blocked,
        (v) => v is String ? _coded(ActionRule.values, v) : bad(),
      ),
      ranking: [
        for (final r in ranking)
          switch (r) {
            {'action': final String action, 'eu': final num? eu} => (
              action: _coded(ActionId.values, action),
              eu: eu?.toDouble(),
            ),
            _ => bad(),
          },
      ],
      notRanked: optional(NotRanked.values, notRanked),
      euGap: gap?.toDouble(),
      confidence: optional(Confidence.values, confidence),
      question: asked,
      voiRp: map(EvidenceId.values, voi, number),
      status: _statusOf(referral, asked),
    );
  }
  bad();
}

CaseStatus _statusOf(ReferralResult referral, EvidenceId? question) =>
    referral.referred
    ? CaseStatus.referred
    : question != null
    ? CaseStatus.asked
    : CaseStatus.recommended;

/// In the order of the rules, whatever the order they were found in.
List<String> ruleCodes(Set<ReferralRule> rules) => [
  for (final r in ReferralRule.values)
    if (rules.contains(r)) r.code,
];

Map<String, double> _byCause(Map<Cause, double> values) => {
  for (final c in Cause.values) c.code: values[c]!,
};
