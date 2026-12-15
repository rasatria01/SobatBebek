// P1 kelompok (D-3): one batch in the list, with its leading case.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../data/cage_store.dart';
import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import '../cage/state_badge.dart';
import '../case/case_tile.dart';
import '../case/providers.dart';

class FlockRow extends ConsumerWidget {
  const FlockRow(
    this.cohort, {
    super.key,
    required this.cages,
    required this.sick,
    this.closed = false,
    this.casesSaid = false,
  });

  final CageCohort cohort;

  /// The names of the kandang it lives in.
  final List<String> cages;
  final bool sick;
  final bool closed;

  /// The screen already says that cases cannot be opened.
  final bool casesSaid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (cohort: batch, :live, :ageWk, recordedToday: _) = cohort.summary;
    // The case tile says "vet" itself; without one the row has to.
    final cases = ref.watch(casesProvider(batch.id)).value ?? const [];
    final unjudged = ref.watch(unjudgedCasesProvider);
    final says = sick && !cases.any((c) => sendsToVet(c, unjudged));
    final row = ListRow(
      vet: says,
      leading: says ? Icons.medical_services : null,
      title: batch.name,
      subtitle: says
          ? l10n.caseStatusReferred
          : closed
          ? null
          : [
              if (cages.isEmpty) l10n.unplacedShort else cages.join(', '),
              l10n.birdCountValue(live),
              if (ageWk != null) l10n.ageWeeksShort(ageWk),
            ].join(' · '),
      // No state for a batch that is sick, closed or in no kandang.
      badge: sick || closed || cages.isEmpty
          ? null
          : StateBadge(
              cageState(
                occupied: true,
                sick: false,
                status: cohort.indicator?.status,
              ),
            ),
      onTap: () => context.push('/cohorts/${batch.id}'),
    );
    if (closed) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        row,
        CohortCases(batch.id, show: ShownCases.leading, saidAbove: casesSaid),
      ],
    );
  }
}
