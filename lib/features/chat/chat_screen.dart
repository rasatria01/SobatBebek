// O-02 (T3-08) chat screen: a question about the ducks, answered with the likely
// cause, the ranked actions and the passages of the knowledge base. The vet
// message (R4) replaces any advice about a cohort that must go there, or that a
// red flag still holds back, old answers included; it is also where such a hold
// gets its cohort and the way to the signs screen. Passages are quoted as
// reading, apart from the app's advice.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/extraction_service.dart' show maxMessageRunes;
import '../../domain/orchestrator/planner.dart' show shownCohortName;
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/reasoning/voi.dart';
import '../../domain/retrieval/ranking.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_text.dart';
import '../case/providers.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import '../referral/referral_screen.dart';
import 'answer_service.dart' show questionReason;
import 'chat_service.dart';
import 'providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _latest = GlobalKey();
  (int, bool)? _shown;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// R4: a reply that sends to the vet opens the signs screen, with what the
  /// message said ticked, or the referral itself.
  void _open(ChatEntry? reply) {
    if (!mounted || reply is! VetEntry) return;
    final VetEntry(:caseId, :flags) = reply;
    if (flags.isEmpty) {
      if (caseId != null) context.push('/cases/$caseId');
    } else if (caseId != null) {
      context.push('/cases/$caseId/signs', extra: flags);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ReferralScreen(
            note: flags.contains(RedFlag.suddenDeath)
                ? AppLocalizations.of(context).signsDeathFound
                : null,
          ),
        ),
      );
    }
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    _open(await ref.read(chatProvider.notifier).send(text));
  }

  Future<void> _pick(String cohortId) async =>
      _open(await ref.read(chatProvider.notifier).pickCohort(cohortId));

  Future<void> _answer(
    AdviceEntry entry,
    EvidenceId question,
    QuestionAnswer answer,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    try {
      _open(
        await ref
            .read(chatProvider.notifier)
            .answerQuestion(entry, question, answer),
      );
    } catch (error) {
      Logger().error('answer not saved: ${error.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  /// Shows the start of what was just added, a pick list included.
  void _follow(ChatState chat) {
    final now = (chat.entries.length, chat.pick != null);
    if (now == _shown) return;
    _shown = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _latest.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fuller = ref.watch(chatProvider).value?.fuller ?? false;
    final saving = ref.watch(chatModeProvider(fuller)).value?.saving ?? false;
    return whenReady(context, ref.watch(chatProvider), (chat) {
      _follow(chat);
      // Little room is left above a keyboard.
      final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.chatTitle),
          actions: [
            if (saving)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Chip(label: Text(l10n.aiSaving)),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // Not lazy: the history is short.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (chat.entries.isEmpty) Text(l10n.chatEmpty),
                      for (final (i, entry) in chat.entries.indexed)
                        _latestOf(
                          chat.pick == null && i == chat.entries.length - 1,
                          _entry(l10n, entry, chat.busy),
                        ),
                      if (chat.pick case final pick?)
                        _latestOf(
                          true,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.chatPickCohort),
                              for (final cohort in pick.cohorts)
                                OutlinedButton(
                                  onPressed: chat.busy
                                      ? null
                                      : () => _pick(cohort.id),
                                  child: Text(cohort.name),
                                ),
                            ],
                          ),
                        ),
                      if (chat.busy) ...[
                        const LinearProgressIndicator(),
                        Semantics(
                          liveRegion: true,
                          child: Text(l10n.chatWorking),
                        ),
                      ],
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.chatFuller),
                        subtitle: Text(l10n.chatFullerHelp),
                        value: chat.fuller,
                        onChanged: chat.busy
                            ? null
                            : ref.read(chatProvider.notifier).setFuller,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        minLines: 1,
                        maxLines: typing ? 2 : 4,
                        maxLength: maxMessageRunes,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: l10n.chatInput,
                          border: const OutlineInputBorder(),
                          counterText: '',
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.chatSend,
                      icon: const Icon(Icons.send),
                      onPressed: chat.busy ? null : _send,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// [child] in its place; the latest is scrolled to and read out.
  Widget _latestOf(bool latest, Widget child) => Padding(
    key: latest ? _latest : null,
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(container: true, liveRegion: latest, child: child),
  );

  Widget _entry(
    AppLocalizations l10n,
    ChatEntry entry,
    bool busy,
  ) => switch (entry) {
    FarmerEntry(:final text) => _Bubble(text ?? l10n.chatHidden),
    NoteEntry() => _Note(entry),
    VetEntry() => _Vet(entry),
    PastAdviceEntry(:final cohortId, :final caseId, :final text) => _Unreferred(
      cohortId,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatPast, style: Theme.of(context).textTheme.labelMedium),
          if (text != null) Text(text),
          _caseButton(l10n, caseId),
        ],
      ),
    ),
    AdviceEntry() => _Unreferred(
      entry.cohortId,
      child: _Advice(
        entry,
        onAnswer: busy ? null : (q, a) => _answer(entry, q, a),
      ),
    ),
  };
}

Widget _caseButton(
  AppLocalizations l10n,
  String caseId, {
  bool enabled = true,
}) => Builder(
  builder: (context) => OutlinedButton(
    onPressed: enabled ? () => context.push('/cases/$caseId') : null,
    child: Text(l10n.chatOpenCase),
  ),
);

class _Bubble extends StatelessWidget {
  const _Bubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Card(
      margin: const EdgeInsets.only(left: 48),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(padding: const EdgeInsets.all(12), child: Text(text)),
    ),
  );
}

/// The name a cohort is shown by.
String _cohortName(WidgetRef ref, AppLocalizations l10n, String? cohortId) =>
    shownCohortName(
      ref
          .watch(cohortsProvider)
          .value
          ?.where((s) => s.cohort.id == cohortId)
          .firstOrNull
          ?.cohort
          .name,
      ref.watch(blocklistProvider).value,
    ) ??
    l10n.caseCohortFallback;

class _Note extends ConsumerWidget {
  const _Note(this.entry);

  final NoteEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    String name() => _cohortName(ref, l10n, entry.cohortId);
    return Text(switch (entry.note) {
      ChatNote.noCohorts => l10n.chatNoCohorts,
      ChatNote.notAsked => l10n.chatNotAsked,
      ChatNote.recordData => l10n.chatRecordData,
      ChatNote.failed => l10n.chatFailed,
      ChatNote.noRecords => l10n.chatNoRecords(name()),
      ChatNote.noDrop => l10n.chatNoDrop(name()),
    });
  }
}

/// R4: the vet message, with the ways to record what was seen. While a hold is
/// in force it names its cohort and leads to the signs screen, or asks which
/// cohort is meant.
class _Vet extends ConsumerWidget {
  const _Vet(this.entry);

  final VetEntry entry;

  Hold? _hold(List<Hold> holds) {
    if (entry.holdId case final id?) {
      return holds.where((h) => h.id == id).firstOrNull;
    }
    // A reply that a hold of another message caused.
    if (entry.cohortId == null && entry.caseId != null) return null;
    return holds.where((h) => holdCovers(h, entry.cohortId)).firstOrNull;
  }

  Future<void> _signs(
    BuildContext context,
    WidgetRef ref,
    Hold hold,
    String cohortId,
  ) async {
    // Taken now: the card may be gone once the hold has its cohort.
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final id = hold.cohortId == cohortId && hold.caseId != null
        ? hold.caseId
        : await ref.read(chatProvider.notifier).signsFor(hold.id, cohortId);
    if (id == null) {
      // The vet either way.
      await navigator.push(
        MaterialPageRoute<void>(builder: (context) => const ReferralScreen()),
      );
    } else {
      await router.push<void>('/cases/$id/signs', extra: hold.flags);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final VetEntry(:cohortId, :caseId, :flags, :holdId, :unjudged) = entry;
    final holds = ref.watch(holdsProvider).value ?? const <Hold>[];
    final hold = _hold(holds);
    final of = hold == null ? cohortId : hold.cohortId;
    // Its buttons wait while a message is being taken.
    final idle = !(ref.watch(chatProvider).value?.busy ?? false);
    // Any hold of the cohort: saving the signs alone would not be enough.
    final awaits =
        hold != null &&
        holds.any((h) => h.cohortId == hold.cohortId && h.awaitsDeaths);
    final deaths = (hold?.flags ?? flags).contains(RedFlag.suddenDeath);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VetCard([unjudged ? l10n.caseNotJudged : l10n.referralMessage]),
        if (hold != null) ...[
          const SizedBox(height: 8),
          Text(
            of == null
                ? [
                    l10n.chatHeldAll,
                    if (awaits) l10n.chatHeldAllDeaths,
                  ].join(' ')
                : awaits
                ? l10n.chatHeldDeaths(_cohortName(ref, l10n, of))
                : l10n.chatHeld(_cohortName(ref, l10n, of)),
          ),
        ],
        if (deaths) ...[
          const SizedBox(height: 8),
          Text(l10n.signsDeathFound),
          if (of != null)
            OutlinedButton(
              onPressed: idle ? () => context.push('/cohorts/$of/day') : null,
              child: Text(l10n.signsRecordDeaths),
            ),
        ],
        if (hold != null)
          if (of != null)
            OutlinedButton(
              onPressed: idle ? () => _signs(context, ref, hold, of) : null,
              child: Text(l10n.signsReport),
            )
          else
            for (final s in ref.watch(cohortsProvider).value ?? const [])
              if (s.cohort.closedAt == null)
                OutlinedButton(
                  onPressed: idle
                      ? () => _signs(context, ref, hold, s.cohort.id)
                      : null,
                  child: Text(_cohortName(ref, l10n, s.cohort.id)),
                )
              else
                const SizedBox.shrink()
        else if (caseId != null)
          // A hold that was dealt with leaves the way to its case.
          if (flags.isEmpty || holdId != null)
            _caseButton(l10n, caseId, enabled: idle)
          else
            OutlinedButton(
              onPressed: idle
                  ? () => context.push('/cases/$caseId/signs', extra: flags)
                  : null,
              child: Text(l10n.signsReport),
            ),
      ],
    );
  }
}

/// Advice about a cohort, gone as soon as a hold covers it or any of its cases
/// sends to the vet (R4), or if that cannot be told.
class _Unreferred extends ConsumerWidget {
  const _Unreferred(this.cohortId, {required this.child});

  final String cohortId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unjudged = ref.watch(unjudgedCasesProvider);
    final read = ref.watch(casesProvider(cohortId));
    final holds = ref.watch(holdsProvider);
    if (read.hasError || holds.hasError) return VetCard([l10n.casesNotOpened]);
    final cases = read.value;
    final held = holds.value;
    if (cases == null || held == null) return const LinearProgressIndicator();
    if (held.where((h) => holdCovers(h, cohortId)).firstOrNull case final h?) {
      return _Vet(VetEntry(cohortId: cohortId, holdId: h.id, flags: h.flags));
    }
    final vet = cases.where((c) => sendsToVet(c, unjudged)).firstOrNull;
    return vet == null ? child : _Vet(VetEntry(caseId: vet.id));
  }
}

class _Advice extends ConsumerWidget {
  const _Advice(this.entry, {required this.onAnswer});

  final AdviceEntry entry;

  /// Null while busy.
  final void Function(EvidenceId, QuestionAnswer)? onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final a = entry.answer;
    // The question is offered only while the case still asks it.
    final view = a.question == null
        ? null
        : ref.watch(caseViewProvider(entry.caseId)).value;
    final question = view != null && view.assessment?.question == a.question
        ? a.question
        : null;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(a.summary, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(a.explanation),
            if (a.fallback != null && a.fallback != questionReason) ...[
              const SizedBox(height: 4),
              Text(l10n.chatTemplateNote, style: text.bodySmall),
            ],
            const SizedBox(height: 8),
            for (final fact in a.facts) Text(fact, style: text.bodySmall),
            if (question != null && questionAnswers.containsKey(question)) ...[
              const SizedBox(height: 12),
              Text(l10n.caseQuestionTitle, style: text.titleSmall),
              Text(
                questionText(
                  l10n,
                  question,
                  feedChangeDays: view!.feedChangeDays!,
                ),
              ),
              Text(l10n.caseQuestionNote, style: text.bodySmall),
              for (final answer in questionAnswers[question]!.keys)
                FilledButton.tonal(
                  onPressed: onAnswer == null
                      ? null
                      : () => onAnswer!(question, answer),
                  child: Text(answerText(l10n, answer)),
                ),
            ],
            const SizedBox(height: 12),
            Text(a.stepsTitle, style: text.titleSmall),
            for (final step in a.steps) ...[
              const SizedBox(height: 8),
              Text(
                step.rank == null ? step.title : '${step.rank}. ${step.title}',
                style: text.titleSmall,
              ),
              Text(step.plan),
            ],
            const SizedBox(height: 12),
            for (final note in a.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(note),
              ),
            if (a.sources.isNotEmpty) ...[
              Text(l10n.chatSources, style: text.titleSmall),
              for (final source in a.sources)
                _source(context, entry.passageOf(source)),
            ],
            _caseButton(l10n, entry.caseId),
          ],
        ),
      ),
    );
  }

  Widget _source(BuildContext context, Passage p) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.menu_book),
    title: Text(p.title),
    subtitle: Text(_byline(AppLocalizations.of(context), p)),
    onTap: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _Quote(p),
    ),
  );
}

String _byline(AppLocalizations l10n, Passage p) => [
  // P-07: told apart from the shipped guides.
  if (p.store == KbStoreKind.user) l10n.libraryFromYours,
  ?p.publisher,
  ?p.year,
  if (p.heading.isNotEmpty) p.heading,
].join(' · ');

/// A passage as its document has it: reading matter, never the app's advice.
class _Quote extends StatelessWidget {
  const _Quote(this.passage);

  final Passage passage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = passage;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatQuoteTitle, style: theme.textTheme.titleMedium),
          Text(l10n.chatQuoteNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Text(p.title, style: theme.textTheme.titleSmall),
          Text(_byline(l10n, p)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline, width: 4),
              ),
            ),
            child: SelectableText(p.text),
          ),
        ],
      ),
    );
  }
}
