// R3 P1 kandang (D-6): the sentence of advice on the status card, taken from
// the stored result of the leading case. No sentence while it is not known.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/orchestrator/status_advice.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_text.dart';
import '../case/providers.dart';

class StatusAdviceLine extends ConsumerWidget {
  const StatusAdviceLine(this.cohortId, {super.key, required this.status});

  final String cohortId;
  final CohortStatus? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unjudged = ref.watch(unjudgedCasesProvider);
    // The same case the tile under the card leads to.
    final leading = vetFirst(
      ref.watch(casesProvider(cohortId)).value ?? const [],
      unjudged,
    ).firstOrNull;
    final usable =
        leading != null &&
        leading.status != CaseStatus.closed &&
        !sendsToVet(leading, unjudged);
    final assessment = status == CohortStatus.turun && usable
        ? ref.watch(caseViewProvider(leading.id)).value?.assessment
        : null;
    final advice = statusAdvice(status: status, leading: assessment);
    if (advice == null) return const SizedBox.shrink();
    return Text(
      statusAdviceText(l10n, advice),
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

/// The words of the sentence, also used by the weekly report (O-03).
String statusAdviceText(AppLocalizations l10n, StatusAdvice advice) =>
    switch (advice.kind) {
      StatusAdviceKind.nothingToTry => l10n.statusNothingToTry,
      StatusAdviceKind.watch => l10n.statusWatch,
      StatusAdviceKind.causeUnclear => l10n.caseCauseUnclear,
      StatusAdviceKind.suspectedCause => l10n.statusSuspectedCause(
        _lowerFirst(causeText(l10n, advice.cause!)),
      ),
    };

String _lowerFirst(String s) =>
    s.substring(0, 1).toLowerCase() + s.substring(1);
