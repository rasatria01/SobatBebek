// O-02 (T3-04): answers about a case. The referral gate (R4) comes first and no
// referred cohort reaches the model. Otherwise LLM call 3 words the facts packet
// and the app checks the words; without them (offline, no key, no calls left, an
// open question, a failed check) the template answer of the same packet is
// shown. Every answer is audited with the path it took and why.
import 'dart:convert';

import '../../core/audit_log.dart';
import '../../core/logger.dart';
import '../../core/result.dart';
import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/orchestrator/planner.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/answer_checks.dart';
import '../../llm/llm_provider.dart';
import '../../llm/prompts/answer_v2.dart';
import '../../llm/schemas/answer_v1.dart';
import '../case/providers.dart';
import 'answer_facts.dart';

/// audit_log kinds, each with the case as ref_id and a hash of what was shown:
/// wording of the model; the template, followed by why; the referral gate (R4);
/// and a case that could not be judged.
const answerModelKind = 'answer_model';
const answerTemplateKind = 'answer_template_';
const answerReferralKind = 'answer_referral';
const answerUnjudgedKind = 'answer_unjudged';

/// Reasons for the template besides an [LlmFailure] or an [AnswerFault] name: a
/// follow-up question is open (K-02), and the case changed while the model was
/// asked.
const questionReason = 'question';
const staleReason = 'stale';

typedef _Facts = ({CaseView view, FactsPacket packet});

Unjudged _none() => const {};

class AnswerService {
  AnswerService(
    this._db, {
    required this.farmId,
    required this.cases,
    required this.llm,
    required this.rules,
    required this.blocklist,
    required this.l10n,
    this.explain,
    Logger? log,
  }) : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;
  final CaseService cases;
  final LlmProvider llm;
  final AnswerRules rules;
  final Blocklist blocklist;
  final AppLocalizations l10n;

  /// For the eval (T3-09): the rule a refused wording broke, which may quote
  /// it. Null in the app, and never logged.
  final void Function(String detail)? explain;
  final Logger _log;

  /// [sources] are the passages found for the question (T3-06). [unjudged] gives
  /// the cases whose report the app could not take in; it is asked again at each
  /// check, since one may be added while the model is asked. [fuller] tries the
  /// stronger model first. [trace] names where the sources came from in the
  /// audit log, and [lead] is said before the summary (T3-08).
  Future<CaseAnswer> answer(
    String caseId, {
    List<AnswerSource> sources = const [],
    Unjudged Function() unjudged = _none,
    bool fuller = false,
    List<String> trace = const [],
    String? lead,
  }) async {
    final (gate, facts, before) = await _read(caseId, sources, unjudged);
    if (facts == null) return _gated(caseId, gate!);
    final packet = facts.packet;
    final input = answerInput(packet);
    if (facts.view.assessment!.question != null) {
      return _show(caseId, facts, input, trace, lead, reason: questionReason);
    }

    AnswerDraft? draft;
    String? reason, model;
    var fellBack = false;
    try {
      final reply = await llm.generateJson(
        instruction: answerInstruction,
        input: input,
        schema: answerSchema,
        fuller: fuller,
        refId: caseId,
      );
      switch (reply) {
        case Err(:final error):
          reason = (error as LlmFailure).name;
        case Ok(:final value):
          model = value.model;
          fellBack = value.fellBack;
          final read = parseAnswer(value.value);
          final fault = read == null
              ? AnswerFault.schema
              : checkAnswer(
                  read,
                  packet,
                  rules: rules,
                  blocklist: blocklist,
                  explain: explain,
                );
          if (fault == null) {
            draft = read;
          } else {
            reason = fault.name;
          }
      }
    } catch (error) {
      // The type only: the message of a fault can quote the answer.
      _log.error('answer not worded: ${error.runtimeType}');
      draft = null;
      reason = LlmFailure.internal.name;
    }

    // A sign reported while the model was asked sends to the vet.
    final (later, now, after) = await _read(caseId, sources, unjudged);
    if (now == null) return _gated(caseId, later!);
    if (after != before) {
      return _show(
        caseId,
        now,
        answerInput(now.packet),
        trace,
        lead,
        reason: staleReason,
      );
    }
    return _show(
      caseId,
      now,
      input,
      trace,
      lead,
      draft: draft,
      reason: reason,
      model: model,
      fellBack: fellBack,
    );
  }

  /// Either the gate that stops an answer, or the facts of one with a mark that
  /// changes when the case or a value shown does.
  Future<(CaseAnswer?, _Facts?, String?)> _read(
    String caseId,
    List<AnswerSource> sources,
    Unjudged Function() unjudged,
  ) async {
    try {
      final row = (await _db.caseDao.byId(caseId))!;
      final others = await cases.cases(cohortId: row.cohortId);
      // R4: a red flag not dealt with yet holds advice back (O-02).
      if (await cases.held(row.cohortId)) {
        return (ReferredAnswer(caseId), null, null);
      }
      // R4: the cohort's, its own first, as on the case screen.
      for (final c in [row, ...others]) {
        if (sendsToVet(c, unjudged())) {
          return (ReferredAnswer(c.id), null, null);
        }
      }
      final cohortName = (await _db.cohortDao.byId(row.cohortId))?.name;
      final view = await cases.view(
        caseId,
        cohortFallback: l10n.caseCohortFallback,
      );
      final assessment = view.assessment;
      if (assessment == null) return (const UnjudgedAnswer(), null, null);
      // Read after the cohort's rows: signs may have been saved between.
      if (sendsToVet(view.row, unjudged()) || assessment.referral.referred) {
        return (ReferredAnswer(caseId), null, null);
      }
      final packet = buildFacts(
        l10n,
        view: view,
        inputs: CaseInputs.fromJson(jsonDecode(view.row.inputsJson!)),
        day: await _db.indicatorDao.forDay(row.cohortId, caseDate(row)),
        cohortName:
            shownCohortName(cohortName, blocklist) ?? l10n.caseCohortFallback,
        blocklist: blocklist,
        sources: sources,
      );
      final mark = jsonEncode([
        view.row.posteriorJson,
        view.row.paramVersion,
        view.row.status.code,
        view.row.signsJson,
        packet.facts,
        {for (final e in packet.slots.entries) e.key: e.value.text},
      ]);
      return (null, (view: view, packet: packet), mark);
    } catch (error) {
      _log.error('case not answered: ${error.runtimeType}');
      return (const UnjudgedAnswer(), null, null);
    }
  }

  Future<CaseAnswer> _gated(String caseId, CaseAnswer gate) async {
    final kind = gate is ReferredAnswer
        ? answerReferralKind
        : answerUnjudgedKind;
    // A failure here must not keep the farmer from being sent to the vet.
    await _audit(caseId, kind, '{}');
    return gate;
  }

  Future<CaseAnswer> _show(
    String caseId,
    _Facts facts,
    String input,
    List<String> trace,
    String? lead, {
    AnswerDraft? draft,
    String? reason,
    String? model,
    bool fellBack = false,
  }) async {
    AdviceAnswer compose(AnswerDraft? draft, String? reason) => composeAnswer(
      l10n,
      facts.view,
      facts.packet,
      draft: draft,
      fallback: reason,
      model: draft == null ? null : model,
      lead: lead,
      fellBack: draft != null && fellBack,
    );
    if (reason != null) _log.warn('template answer: $reason');
    final answer = compose(draft, reason);
    final logged = await _audit(
      caseId,
      reason == null ? answerModelKind : '$answerTemplateKind$reason',
      jsonEncode({
        'packet': input,
        'summary': answer.summary,
        'explanation': answer.explanation,
        'steps': [
          for (final s in answer.steps) [s.title, s.plan],
        ],
      }),
      model: model,
      paramVersion: [facts.view.row.paramVersion, ...trace].join(','),
    );
    // Wording of the model is not shown without its trace.
    return logged || draft == null
        ? answer
        : compose(null, LlmFailure.internal.name);
  }

  Future<bool> _audit(
    String caseId,
    String kind,
    String payload, {
    String? model,
    String? paramVersion,
  }) async {
    try {
      await _db.transaction(
        () => AuditLogWriter(_db).append(
          farmId: farmId,
          kind: kind,
          refId: caseId,
          model: model,
          paramVersion: [
            'answer_prompt:$answerPromptVersion',
            'answer:${rules.version}',
            ?paramVersion,
          ].join(','),
          payload: payload,
        ),
      );
      return true;
    } catch (error) {
      _log.error('answer not audited: ${error.runtimeType}');
      return false;
    }
  }
}
