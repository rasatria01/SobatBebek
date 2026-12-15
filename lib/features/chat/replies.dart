// O-02 (D-4): the answers and notes of the chat.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/voi.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_text.dart';
import '../case/providers.dart';
import 'answer_service.dart' show questionReason;
import 'chat_service.dart';
import 'sources.dart';

/// "Buka hasil pemeriksaan".
class CaseButton extends StatelessWidget {
  const CaseButton(this.caseId, {this.enabled = true, super.key});

  final String caseId;
  final bool enabled;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: enabled ? () => context.push('/cases/$caseId') : null,
    child: Text(AppLocalizations.of(context).chatOpenCase),
  );
}

/// Under words of the model.
class _CanBeWrong extends StatelessWidget {
  const _CanBeWrong();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      AppLocalizations.of(context).chatCanBeWrong,
      style: Theme.of(context).textTheme.bodySmall,
    ),
  );
}

/// An answer in words, of the model or built in.
class Reply extends StatelessWidget {
  const Reply(this.entry, {super.key});

  final ReplyEntry entry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(entry.text),
      for (final note in entry.notes) ...[
        const SizedBox(height: 8),
        Text(note),
      ],
      if (entry.model != null) const _CanBeWrong(),
      SourceList([for (final s in entry.sources) entry.passageOf(s)]),
      if (entry.caseId case final caseId?) CaseButton(caseId),
    ],
  );
}

class PastReply extends StatelessWidget {
  const PastReply(this.entry, {super.key});

  final PastAdviceEntry entry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        AppLocalizations.of(context).chatPast,
        style: Theme.of(context).textTheme.labelMedium,
      ),
      if (entry.text case final text?) Text(text),
      if (entry.free) const _CanBeWrong(),
      if (entry.caseId case final caseId?) CaseButton(caseId),
    ],
  );
}

class Note extends StatelessWidget {
  const Note(this.note, {super.key});

  final ChatNote note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(switch (note) {
      ChatNote.notAsked => l10n.chatNotAsked,
      ChatNote.recordData => l10n.chatRecordData,
      ChatNote.failed => l10n.chatFailed,
      ChatNote.photo => l10n.chatPhotoUnreadable,
    });
  }
}

/// The built-in answer about a case, with its follow-up question (K-02).
class Advice extends ConsumerWidget {
  const Advice(this.entry, {required this.onAnswer, super.key});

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(a.summary, style: text.titleMedium),
        const SizedBox(height: 8),
        Text(a.explanation),
        if (a.fallback != questionReason) ...[
          const SizedBox(height: 4),
          Text(l10n.chatTemplateNote, style: text.bodySmall),
        ],
        const SizedBox(height: 8),
        for (final fact in a.facts) Text(fact, style: text.bodySmall),
        if (question != null && questionAnswers.containsKey(question)) ...[
          const SizedBox(height: 12),
          Text(l10n.caseQuestionTitle, style: text.titleSmall),
          Text(
            questionText(l10n, question, feedChangeDays: view!.feedChangeDays!),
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
          Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(note)),
        SourceList([for (final s in a.sources) entry.passageOf(s)]),
        CaseButton(entry.caseId),
      ],
    );
  }
}
