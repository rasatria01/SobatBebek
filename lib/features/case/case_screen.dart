// R3 case and alert screen (T2-06 · R-01, R-02, R-04, K-02): the likely cause,
// the evidence that mattered, the offered actions with their plans and at most
// one follow-up question, all in fixed wording from the stored result. A case
// of a cohort with a referral, its own or another, shows the referral screen
// instead. Offline, no LLM.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/vet_card.dart';
import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/orchestrator/planner.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/catalog.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/reasoning/utility.dart';
import '../../domain/reasoning/voi.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../decisions/decision_section.dart';
import '../record/providers.dart';
import '../referral/referral_screen.dart';
import 'case_text.dart';
import 'providers.dart';

class CaseScreen extends ConsumerWidget {
  const CaseScreen(this.caseId, {super.key});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    caseViewProvider(caseId),
  )) {
    // Never a bare failure: this may be a referred case (R4).
    AsyncValue(:final error?, :final stackTrace) => () {
      Logger().error('case not read', error, stackTrace);
      return ReferralScreen(note: AppLocalizations.of(context).caseNotOpened);
    }(),
    AsyncValue(:final value?) => _Case(value),
    _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
  };
}

class _Case extends ConsumerStatefulWidget {
  const _Case(this.view);

  final CaseView view;

  @override
  ConsumerState<_Case> createState() => _CaseState();
}

class _CaseState extends ConsumerState<_Case> {
  bool _busy = false;

  Future<void> _answer(EvidenceId question, QuestionAnswer answer) async {
    setState(() => _busy = true);
    final controller = ref.read(caseControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    final id = widget.view.row.id;
    try {
      await controller.answer(id, question, answer);
    } on CaseNotJudged catch (error, stack) {
      // The controller keeps the case with the vet.
      Logger().error('answer not judged', error, stack);
    } on StateError catch (error, stack) {
      // The case asks something else by now: the new view shows it.
      Logger().error('question no longer asked', error, stack);
    } catch (error, stack) {
      Logger().error('answer not saved', error, stack);
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    if (!mounted) return;
    try {
      // The old question stays disabled until the case is read again.
      await ref.read(caseViewProvider(id).future);
    } catch (_) {
      // The screen shows a failed read itself.
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resend(String caseId, ReportedSigns signs) async {
    try {
      await ref.read(caseControllerProvider).reportSigns(caseId, signs);
    } catch (error, stack) {
      // The controller keeps what is still unsaved.
      Logger().error('signs not judged', error, stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (:row, evidence: _, :assessment, :actions, :feedChangeDays) =
        widget.view;
    final name = ref
        .watch(cohortsProvider)
        .value
        ?.where((s) => s.cohort.id == row.cohortId)
        .firstOrNull
        ?.cohort
        .name;
    final header = l10n.caseHeader(
      shownCohortName(name, ref.watch(blocklistProvider).value) ??
          l10n.caseCohortFallback,
      MaterialLocalizations.of(context).formatMediumDate(caseDate(row)),
    );
    final unjudged = ref.watch(unjudgedCasesProvider);
    final cohortCases = ref.watch(casesProvider(row.cohortId));
    // R4: a red flag of the chat not dealt with yet (O-02).
    final holds = ref.watch(holdsProvider);
    final covering = [
      for (final h in holds.value ?? const <Hold>[])
        if (holdCovers(h, row.cohortId)) h,
    ];
    final mine = covering.where((h) => h.cohortId != null).firstOrNull;
    final action = mine != null
        ? (
            label: l10n.signsReport,
            onPressed: () =>
                context.push<void>('/cases/${row.id}/signs', extra: mine.flags),
          )
        : covering.isEmpty
        ? null
        : (label: l10n.chatTitle, onPressed: () => context.push<void>('/chat'));
    final heldName =
        shownCohortName(name, ref.watch(blocklistProvider).value) ??
        l10n.caseCohortFallback;
    final heldNote = mine != null
        ? covering.any((h) => h.cohortId != null && h.awaitsDeaths)
              ? l10n.chatHeldDeaths(heldName)
              : l10n.chatHeld(heldName)
        : covering.isEmpty
        ? null
        : [
            l10n.chatHeldAll,
            if (covering.any((h) => h.awaitsDeaths)) l10n.chatHeldAllDeaths,
          ].join(' ');
    final own =
        sendsToVet(row, unjudged) || (assessment?.referral.referred ?? false);
    final vetCases = [
      for (final c in cohortCases.value ?? const <CaseRecord>[])
        if (sendsToVet(c, unjudged)) c,
    ];
    if (own || vetCases.isNotEmpty) {
      final other = vetCases.where((c) => c.id != row.id).firstOrNull;
      CaseAction? vet(List<CaseAction>? from) =>
          from?.where((a) => a.action == ActionId.a4).firstOrNull;
      final unsaved = [
        row.id,
        for (final c in vetCases) c.id,
      ].where((id) => unjudged[id] != null).firstOrNull;
      // Not while signs wait to be saved: a summary would miss them. Nor of
      // another case while this one sends to the vet without a referral yet.
      final shareId = unsaved != null
          ? null
          : assessment?.referral.referred ?? false
          ? row.id
          : own
          ? null
          : vetCases
                .where((c) => c.status == CaseStatus.referred)
                .firstOrNull
                ?.id;
      return ReferralScreen(
        header: header,
        action: action,
        shareCaseId: shareId,
        sameDay:
            (assessment?.referral.sameDayContact ?? false) ||
            vetCases.any(asksSameDay),
        vetAction: own
            ? vet(actions)
            : other == null
            ? null
            : vet(ref.watch(caseViewProvider(other.id)).value?.actions),
        note: unsaved != null
            ? l10n.signsNotSaved
            : unjudged.containsKey(row.id)
            ? l10n.caseReportNotJudged
            : own || other == null
            ? null
            : l10n.caseOtherReferred,
        onRetry: unsaved == null
            ? null
            : () => _resend(unsaved, unjudged[unsaved]!),
      );
    }
    // Without the cohort's other cases and holds a red flag could be missed
    // (R4).
    if (cohortCases.hasError || holds.hasError) {
      return ReferralScreen(header: header, note: l10n.casesNotOpened);
    }
    if (action != null) {
      return ReferralScreen(header: header, note: heldNote, action: action);
    }
    if (!cohortCases.hasValue || !holds.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.caseTitle)),
      body: SafeArea(
        // Not lazy: a short page.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(header),
              const SizedBox(height: 12),
              if (assessment == null) ...[
                VetCard([l10n.caseNotJudged]),
                const SizedBox(height: 12),
                _reportButton(l10n),
              ] else ...[
                if ((row.engineVersion ?? 0) < caseEngineVersion) ...[
                  Text(l10n.caseOlderEngine),
                  const SizedBox(height: 12),
                ],
                if (assessment.question case final question?
                    when questionAnswers.containsKey(question))
                  _question(l10n, question, feedChangeDays!),
                ..._cause(l10n, assessment),
                const SizedBox(height: 16),
                _signs(l10n, assessment.referral),
                ..._actions(l10n, assessment, actions),
                if (assessment.notRanked == null && actions.isNotEmpty)
                  DecisionSection(row),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    context.push('/cohorts/${row.cohortId}/dashboard'),
                child: Text(l10n.dashboardOpen),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportButton(AppLocalizations l10n) => OutlinedButton.icon(
    onPressed: () => context.push('/cases/${widget.view.row.id}/signs'),
    icon: const Icon(Icons.warning_amber),
    label: Text(l10n.signsReport),
  );

  /// What the referral gate could not rule out. No referral is not "all clear".
  Widget _signs(AppLocalizations l10n, ReferralResult referral) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (referral.unchecked.isNotEmpty) ...[
            Text(
              l10n.signsUncheckedTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(l10n.signsUncheckedBody),
            for (final rule in ReferralRule.values)
              if (referral.unchecked.contains(rule))
                _bullet(uncheckedText(l10n, rule)),
            const SizedBox(height: 8),
          ],
          _reportButton(l10n),
        ],
      ),
    ),
  );

  Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•  '),
        Expanded(child: Text(text)),
      ],
    ),
  );

  Widget _question(AppLocalizations l10n, EvidenceId question, int days) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.caseQuestionTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              questionText(l10n, question, feedChangeDays: days),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.caseQuestionNote),
            const SizedBox(height: 8),
            for (final answer in questionAnswers[question]!.keys)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FilledButton(
                  onPressed: _busy ? null : () => _answer(question, answer),
                  child: Text(answerText(l10n, answer)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _cause(AppLocalizations l10n, CaseAssessment a) {
    final text = Theme.of(context).textTheme;
    final top = leadingCause(a);
    // Only what raised the cause, strongest first.
    final signs = raisingSigns(a, top);
    return [
      const SizedBox(height: 20),
      Text(l10n.caseCauseTitle, style: text.titleMedium),
      const SizedBox(height: 4),
      Text(causeText(l10n, top), style: text.titleLarge),
      if (a.confidence case final confidence?) ...[
        Text(confidenceText(l10n, confidence)),
        if (confidence == Confidence.rendah) Text(l10n.caseCauseUnclear),
      ],
      const SizedBox(height: 12),
      Text(l10n.caseEvidenceTitle, style: text.titleSmall),
      if (signs.isEmpty) Text(l10n.caseEvidenceNone),
      for (final e in signs) _bullet(evidenceText(l10n, e, a.observed[e]!)),
    ];
  }

  List<Widget> _actions(
    AppLocalizations l10n,
    CaseAssessment a,
    List<CaseAction> actions,
  ) {
    final text = Theme.of(context).textTheme;
    final ranked = a.notRanked == null;
    final price =
        a.notRanked == NotRanked.noEggPrice ||
        a.notRanked == NotRanked.noFeedPrice;
    return [
      const SizedBox(height: 20),
      Text(
        ranked ? l10n.caseActionsTitle : l10n.caseOptionsTitle,
        style: text.titleMedium,
      ),
      if (!ranked) ...[
        const SizedBox(height: 4),
        Text(switch (a.notRanked) {
          NotRanked.noEggPrice => l10n.caseNoEggPrice,
          NotRanked.noFeedPrice => l10n.caseNoFeedPrice,
          _ => l10n.caseNoLiveBirds,
        }),
        if (price) ...[
          Text(l10n.casePriceLate, style: text.bodySmall),
          TextButton(
            onPressed: () => context.push('/settings'),
            child: Text(l10n.casePriceOpen),
          ),
        ],
      ],
      for (final action in actions)
        Card(
          margin: const EdgeInsets.only(top: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Numbered only where there is an order.
                Text(
                  ranked ? '${action.rank}. ${action.title}' : action.title,
                  style: text.titleSmall,
                ),
                if (action.confidence case final confidence? when ranked)
                  Text(confidenceText(l10n, confidence), style: text.bodySmall),
                const SizedBox(height: 8),
                Text(action.plan),
              ],
            ),
          ),
        ),
    ];
  }
}
