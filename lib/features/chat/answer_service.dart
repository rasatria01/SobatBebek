// O-02 (T3-04, D-4): answers a question. The referral gate (R4) comes first and
// again after the model was asked. LLM call 3 answers in its own words; the
// answer is shown only if it passes the checks of lib/domain/safety. Without it
// (offline, no key, no calls left, an open follow-up question, a failed check)
// the built-in answer is shown. Every answer is audited with the path it took
// and why.
import 'dart:convert';

import '../../core/audit_log.dart';
import '../../core/logger.dart';
import '../../core/result.dart';
import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/orchestrator/records_packet.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/safety/blocklist.dart';
import '../../domain/safety/reply_checks.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/llm_provider.dart';
import '../../llm/prompts/answer_v3.dart';
import '../../llm/schemas/answer_v3.dart';
import '../case/providers.dart';
import 'answer_facts.dart';
import 'records_reader.dart';

/// audit_log kinds, each with the case or batch as ref_id and a hash of what
/// was sent and shown: an answer of the model; the built-in answer, followed by
/// why; the referral gate (R4); and a case that could not be judged.
const answerModelKind = 'answer_model';
const answerTemplateKind = 'answer_template_';
const answerReferralKind = 'answer_referral';
const answerUnjudgedKind = 'answer_unjudged';

/// Reasons for the built-in answer besides an [LlmFailure] or a [ReplyFault]
/// name: a follow-up question is open (K-02), and the records changed while the
/// model was asked.
const questionReason = 'question';
const staleReason = 'stale';

/// The model could not read the message (M4), so no answer is asked of it.
const unreadReason = 'unread';

typedef _Context = ({
  CaseView? view,
  FactsPacket? facts,
  RecordsPacket? records,
  List<AnswerSource> sources,
});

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
  final ReplyRules rules;
  final Blocklist blocklist;
  final AppLocalizations l10n;

  /// For the eval (T3-09): what a refused answer broke, which may quote it.
  /// Null in the app, and never logged.
  final void Function(String detail)? explain;
  final Logger _log;

  /// [request] is what the pipeline found, its sources aside: [sources] are the
  /// passages found for the question (T3-06). [unjudged] gives the cases whose
  /// report the app could not take in; it is asked again at each check, since
  /// one may be added while the model is asked. [trace] names where the sources
  /// came from in the audit log.
  Future<ChatAnswer> answer(
    AnswerRequest<Object?> request, {
    List<AnswerSource> sources = const [],
    Unjudged Function() unjudged = _none,
    List<String> trace = const [],
  }) async {
    final (gate, context, before) = await _read(request, sources, unjudged);
    if (context == null) return _gated(request, gate!);
    if (context.view?.assessment?.question != null) {
      return _show(request, context, trace, reason: questionReason);
    }
    if (request.unread) {
      return _show(request, context, trace, reason: unreadReason);
    }

    final input = answerInput(
      request.question,
      records: context.records,
      sources: context.sources,
    );
    String? text, reason, model;
    var fellBack = false;
    try {
      final reply = await llm.generateJson(
        instruction: answerInstruction,
        input: input,
        schema: answerSchema,
        fuller: request.fuller,
        refId: request.caseId ?? request.attached,
      );
      switch (reply) {
        case Err(:final error):
          reason = (error as LlmFailure).name;
        case Ok(:final value):
          model = value.model;
          fellBack = value.fellBack;
          final read = parseAnswer(value.value);
          final fault = read == null
              ? null
              : checkReply(
                  read,
                  records: context.records,
                  rules: rules,
                  blocklist: blocklist,
                  explain: explain,
                );
          if (read == null) {
            reason = LlmFailure.invalidResponse.name;
          } else if (fault != null) {
            reason = fault.name;
          } else {
            text = read;
          }
      }
    } catch (error) {
      // The type only: the message of a fault can quote the answer.
      _log.error('answer not had: ${error.runtimeType}');
      text = null;
      reason = LlmFailure.internal.name;
    }

    // A sign reported while the model was asked sends to the vet.
    final (later, now, after) = await _read(request, sources, unjudged);
    if (now == null) return _gated(request, later!);
    if (after != before) {
      return _show(request, now, trace, reason: staleReason);
    }
    return _show(
      request,
      now,
      trace,
      sent: input,
      text: text,
      reason: reason,
      model: model,
      fellBack: fellBack,
    );
  }

  /// Either the gate that stops an answer, or what one is made of with a mark
  /// that changes when a case or a value sent does.
  Future<(ChatAnswer?, _Context?, String?)> _read(
    AnswerRequest<Object?> request,
    List<AnswerSource> sources,
    Unjudged Function() unjudged,
  ) async {
    final caseId = request.caseId;
    try {
      final row = caseId == null ? null : (await _db.caseDao.byId(caseId))!;
      final meant = row?.cohortId ?? request.meant;
      // R4: a red flag not dealt with yet holds advice back (O-02).
      if (await cases.held(meant)) {
        return (ReferredAnswer(caseId), null, null);
      }
      // R4: the batch's cases, its own first, as on the case screen.
      final others = meant == null
          ? const <CaseRecord>[]
          : await cases.cases(cohortId: meant);
      for (final c in [?row, ...others]) {
        if (sendsToVet(c, unjudged())) {
          return (ReferredAnswer(c.id), null, null);
        }
      }
      CaseView? view;
      if (caseId != null) {
        view = await cases.view(
          caseId,
          cohortFallback: l10n.caseCohortFallback,
        );
        final assessment = view.assessment;
        if (assessment == null) return (const UnjudgedAnswer(), null, null);
        // Read after the batch's rows: signs may have been saved between.
        if (sendsToVet(view.row, unjudged()) || assessment.referral.referred) {
          return (ReferredAnswer(caseId), null, null);
        }
      }
      final attached = request.attached;
      final records = attached == null
          ? null
          : await readRecords(
              _db,
              farmId: farmId,
              cohortId: attached,
              l10n: l10n,
              blocklist: blocklist,
              view: view,
            );
      final facts = view == null
          ? null
          : buildFacts(
              l10n,
              view: view,
              inputs: CaseInputs.fromJson(jsonDecode(view.row.inputsJson!)),
              day: await _db.indicatorDao.forDay(
                view.row.cohortId,
                caseDate(view.row),
              ),
              cohortName: records!.batch,
              blocklist: blocklist,
              sources: sources,
            );
      final mark = jsonEncode([
        view?.row.posteriorJson,
        view?.row.paramVersion,
        view?.row.status.code,
        view?.row.signsJson,
        facts?.facts,
        records?.toJson(),
      ]);
      return (
        null,
        (
          view: view,
          facts: facts,
          records: records,
          sources: facts?.sources ?? usableSources(sources, blocklist),
        ),
        mark,
      );
    } catch (error) {
      _log.error('question not answered: ${error.runtimeType}');
      return (const UnjudgedAnswer(), null, null);
    }
  }

  Future<ChatAnswer> _gated(
    AnswerRequest<Object?> request,
    ChatAnswer gate,
  ) async {
    final kind = gate is ReferredAnswer
        ? answerReferralKind
        : answerUnjudgedKind;
    // A failure here must not keep the farmer from being sent to the vet.
    await _audit(request.caseId ?? request.meant, kind, '{}');
    return gate;
  }

  /// The built-in answer: of the case, else what the records or their absence
  /// let the app say.
  ChatAnswer _builtIn(
    AnswerRequest<Object?> request,
    _Context context,
    String reason,
  ) {
    if (context.view case final view?) {
      return composeAnswer(
        l10n,
        view,
        context.facts!,
        fallback: reason,
        lead: request.records == RecordsReading.steadyButReported
            ? l10n.chatNoDropLead
            : null,
      );
    }
    final batch = context.records?.batch;
    return PlainAnswer(
      text: batch == null
          ? l10n.chatGeneralFallback
          : request.records == RecordsReading.missing
          ? l10n.chatNoRecords(batch)
          : l10n.chatNoDrop(batch),
      sources: context.sources,
      fallback: reason,
    );
  }

  Future<ChatAnswer> _show(
    AnswerRequest<Object?> request,
    _Context context,
    List<String> trace, {
    String? sent,
    String? text,
    String? reason,
    String? model,
    bool fellBack = false,
  }) async {
    if (reason != null) _log.warn('built-in answer: $reason');
    final assessment = context.view?.assessment;
    final answer = text == null
        ? _builtIn(request, context, reason!)
        : FreeAnswer(
            text: text,
            notes: [
              if (fellBack) l10n.chatFullerUnused,
              if (assessment != null) ?uncheckedNote(l10n, assessment),
            ],
            sources: context.sources,
            model: model!,
          );
    final logged = await _audit(
      request.caseId ?? request.attached,
      reason == null ? answerModelKind : '$answerTemplateKind$reason',
      jsonEncode({
        'sent': sent,
        'shown': switch (answer) {
          FreeAnswer(:final text) || PlainAnswer(:final text) => text,
          AdviceAnswer() => [
            answer.summary,
            answer.explanation,
            for (final s in answer.steps) ...[s.title, s.plan],
          ],
          ReferredAnswer() || UnjudgedAnswer() => null,
        },
      }),
      model: model,
      paramVersion: [?context.view?.row.paramVersion, ...trace].join(','),
    );
    // Words of the model are not shown without their trace.
    return logged || answer is! FreeAnswer
        ? answer
        : _builtIn(request, context, LlmFailure.internal.name);
  }

  Future<bool> _audit(
    String? refId,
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
          refId: refId,
          model: model,
          paramVersion: [
            'answer_prompt:$answerPromptVersion',
            'answer:${rules.version}',
            if (paramVersion != null && paramVersion.isNotEmpty) paramVersion,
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
