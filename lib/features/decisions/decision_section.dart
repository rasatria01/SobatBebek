// O-05 on the case screen: the way to decide on the top action, then the
// decision and its day 7 and day 14 checks. Offline, no LLM; the numbers come
// from the stored outcomes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/logger.dart';
import '../../data/database.dart';
import '../../data/decision_service.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';

String choiceText(AppLocalizations l10n, DecisionChoice choice) =>
    switch (choice) {
      DecisionChoice.accept => l10n.decisionAccept,
      DecisionChoice.modify => l10n.decisionModify,
      DecisionChoice.reject => l10n.decisionReject,
    };

class DecisionSection extends ConsumerWidget {
  const DecisionSection(this.row, {super.key});

  final CaseRecord row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final read = ref.watch(caseDecisionProvider(row.id));
    if (read.error case final error?) {
      Logger().error('decision not read', error, read.stackTrace!);
      return Text(l10n.decisionNotRead);
    }
    final value = read.value;
    if (value == null) return const SizedBox.shrink();
    if (value.made case final made?) return _made(context, l10n, made);
    if (!value.open) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(l10n.decisionOpenNote),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => context.push('/cases/${row.id}/decide'),
          child: Text(l10n.decisionOpen),
        ),
      ],
    );
  }

  Widget _made(BuildContext context, AppLocalizations l10n, DecisionView made) {
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    String percent(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
    List<String> result(Check c, bool last) {
      final o = c.outcome;
      if (o == null) return [l10n.outcomePending];
      final before = o.hdp7Before, after = o.hdp7After;
      if (before == null || after == null) return [l10n.outcomeFewRecords];
      return [
        l10n.outcomeFigures(percent(before), percent(after)),
        if (last)
          switch (o.recovered) {
            true => l10n.outcomeRecovered,
            false => l10n.outcomeNotRecovered,
            null => l10n.outcomeNoVerdict,
          },
      ];
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.decisionTitle, style: text.titleSmall),
            Text(
              l10n.decisionDone(
                choiceText(l10n, made.decision.choice),
                dates.formatMediumDate(jakartaDate(made.decision.decidedAt)),
              ),
            ),
            if (made.reason case final reason?)
              Text(l10n.decisionReasonShown(reason)),
            const SizedBox(height: 8),
            Text(
              l10n.decisionChecksNote(
                made.checks.first.day,
                made.checks.last.day,
              ),
            ),
            for (final check in made.checks) ...[
              const SizedBox(height: 8),
              Text(
                l10n.outcomeCheck(
                  check.day,
                  dates.formatMediumDate(check.date),
                ),
                style: text.labelLarge,
              ),
              for (final line in result(check, check == made.checks.last))
                Text(line),
            ],
          ],
        ),
      ),
    );
  }
}
