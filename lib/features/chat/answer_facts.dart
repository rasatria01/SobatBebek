// O-02 (T3-04): the facts packet of a judged case, and the template answer built
// from it, which is complete without the model. Every number, cause, action and
// source on screen comes from here; wording of the model only joins it.
import 'package:intl/intl.dart';

import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/reasoning/utility.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/prompts/answer_v1.dart';
import '../../llm/schemas/answer_v1.dart';
import '../case/case_text.dart';

/// What a question about a case is answered with.
sealed class CaseAnswer {
  const CaseAnswer();
}

/// R4: the referral gate is shown, with no advice.
final class ReferredAnswer extends CaseAnswer {
  const ReferredAnswer(this.caseId);

  final String caseId;
}

/// The case could not be judged or read: the farmer is sent to a vet.
final class UnjudgedAnswer extends CaseAnswer {
  const UnjudgedAnswer();
}

typedef AnswerStep = ({int? rank, String title, String plan});

final class AdviceAnswer extends CaseAnswer {
  const AdviceAnswer({
    required this.summary,
    required this.explanation,
    required this.facts,
    required this.stepsTitle,
    required this.steps,
    required this.notes,
    required this.sources,
    required this.question,
    required this.fallback,
    required this.model,
  });

  final String summary;
  final String explanation;

  /// The numbers in the app's own words, shown with every answer, and the cause
  /// beside wording of the model.
  final List<String> facts;
  final String stepsTitle;

  /// In the order of the app; a rank only where there is one.
  final List<AnswerStep> steps;
  final List<String> notes;
  final List<AnswerSource> sources;

  /// The follow-up question (K-02) still open, for its pick list.
  final EvidenceId? question;

  /// Why this is the template answer; null if the model worded it.
  final String? fallback;
  final String? model;
}

final _decimal = NumberFormat('#,##0.0', 'id');
final _whole = NumberFormat('#,##0', 'id');

/// The packet of a case that was judged and is not referred (R4). [day] holds
/// the indicators of the case's day; what is missing there or in [inputs] reads
/// as unknown, never as zero. A source the R4 blocklist refuses is left out.
FactsPacket buildFacts(
  AppLocalizations l10n, {
  required CaseView view,
  required CaseInputs inputs,
  required IndicatorDay? day,
  required String cohortName,
  required Blocklist blocklist,
  List<AnswerSource> sources = const [],
}) {
  final a = view.assessment;
  if (a == null || a.referral.referred) {
    throw StateError('no advice for this case');
  }
  // One decimal, so that a change too small to show is no change.
  double? tenths(num? v) => v == null ? null : (v * 10).round() / 10;
  final change = tenths(day?.dHdp7);
  final e2 = view.evidence[EvidenceId.e2]?.inputs;
  final gap = tenths(e2?['mean_gap'] as num?);
  final gapDays = e2?['gap_days'] as num?;
  final unknown = l10n.answerValueUnknown;
  String? signed(
    double? v,
    String Function(String) below,
    String Function(String) above,
    String level,
  ) => v == null
      ? null
      : v == 0
      ? level
      : (v < 0 ? below : above)(_decimal.format(v.abs()));
  String? shown(num? v, NumberFormat format, String Function(String) unit) =>
      v == null ? null : unit(format.format(v));
  final hdp7 = shown(day?.hdp7, _decimal, l10n.answerPercent);
  final changed = signed(
    change,
    l10n.answerChangeDown,
    l10n.answerChangeUp,
    l10n.answerChangeNone,
  );
  final fromCurve = signed(
    gap,
    l10n.answerGapBelow,
    l10n.answerGapAbove,
    l10n.answerGapNone,
  );
  // Those the model may place; the others are in the app's lines only.
  final numbers = {'n:hdp7': hdp7, 'n:d_hdp7': changed};
  final facts = [
    l10n.answerFactHdp(hdp7 ?? unknown),
    l10n.answerFactChange(changed ?? unknown),
    fromCurve == null || gapDays == null
        ? l10n.answerFactGapUnknown(unknown)
        : l10n.answerFactGap(_whole.format(gapDays), fromCurve),
    l10n.answerFactFeed(shown(day?.feedG, _whole, l10n.answerFeed) ?? unknown),
    l10n.answerFactAge(shown(inputs.ageWk, _whole, l10n.answerAge) ?? unknown),
    l10n.answerFactLive(
      shown(inputs.liveBirds, _whole, l10n.answerBirds) ?? unknown,
    ),
  ];

  Slot same(String text) => (meaning: text, text: text);
  final cause = leadingCause(a);
  final signs = raisingSigns(a, cause);
  final causeName = cause.code.toUpperCase();
  final signNames = [for (final e in signs) e.code.toUpperCase()];
  final slots = <String, Slot>{
    cohortKey: (meaning: answerCohortMeaning, text: cohortName),
    for (final MapEntry(:key, :value) in numbers.entries)
      key: (
        meaning:
            '${answerNumberMeanings[key]!}'
            '${value == null ? answerUnknownMeaning : ''}',
        text: value ?? unknown,
      ),
    causeName: same(causeText(l10n, cause)),
    for (final e in signs)
      e.code.toUpperCase(): same(evidenceText(l10n, e, a.observed[e]!)),
  };
  final ids = <int>{};
  return FactsPacket(
    slots: slots,
    cause: causeName,
    signs: signNames,
    confidence: switch (a.confidence) {
      null => null,
      final c => confidenceText(l10n, c),
    },
    facts: facts,
    sources: [
      for (final s in sources)
        if (![s.title, s.section, s.text].any(blocklist.isBlocked) &&
            ids.add(s.id))
          s,
    ],
  );
}

/// The answer for [packet]: worded by [draft], which must have passed
/// checkAnswer, or else by the template, [fallback] saying why.
AdviceAnswer composeAnswer(
  AppLocalizations l10n,
  CaseView view,
  FactsPacket packet, {
  AnswerDraft? draft,
  String? fallback,
  String? model,
  String? lead,
  bool fellBack = false,
}) {
  final a = view.assessment!;
  String slot(String name) => packet.slots[name]!.text;
  String lowerFirst(String s) =>
      s.substring(0, 1).toLowerCase() + s.substring(1);
  final ranked = a.notRanked == null;
  // The template quotes nothing, so it lists every passage of the packet.
  final sources = [
    for (final s in packet.sources)
      if (draft == null || draft.cited.contains(s.id)) s,
  ];
  return AdviceAnswer(
    summary: [
      ?lead,
      draft == null
          ? l10n.answerSummary(slot(cohortKey), lowerFirst(slot(packet.cause)))
          : packet.fill(draft.summary),
    ].join('\n'),
    explanation: draft != null
        ? packet.fill(draft.explanation)
        : packet.signs.isEmpty
        ? l10n.caseEvidenceNone
        : l10n.answerSigns(
            [for (final s in packet.signs) lowerFirst(slot(s))].join('; '),
          ),
    // The template's summary names the cause already.
    facts: [
      if (draft != null) l10n.answerFactCause(slot(packet.cause)),
      ...packet.facts,
    ],
    stepsTitle: ranked ? l10n.caseActionsTitle : l10n.caseOptionsTitle,
    steps: [
      for (final x in view.actions)
        (rank: ranked ? x.rank : null, title: x.title, plan: x.plan),
    ],
    notes: [
      if (fellBack) l10n.chatFullerUnused,
      ?packet.confidence,
      if (a.confidence == Confidence.rendah) l10n.caseCauseUnclear,
      ?switch (a.notRanked) {
        null || NotRanked.referred => null,
        NotRanked.noEggPrice => l10n.caseNoEggPrice,
        NotRanked.noFeedPrice => l10n.caseNoFeedPrice,
        NotRanked.noLiveBirds => l10n.caseNoLiveBirds,
      },
      // R4: no referral is not "all clear".
      if (a.referral.unchecked.isNotEmpty)
        [
          l10n.signsUncheckedTitle,
          l10n.signsUncheckedBody,
          for (final rule in ReferralRule.values)
            if (a.referral.unchecked.contains(rule)) uncheckedText(l10n, rule),
        ].join('\n'),
      if (sources.isEmpty) l10n.answerNoSource,
    ],
    sources: sources,
    question: a.question,
    fallback: fallback,
    model: model,
  );
}
