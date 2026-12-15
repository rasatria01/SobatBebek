// P1 kandang (D-2): the batch in a kandang and the figures of the kandang.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';
import 'fact_list.dart';
import 'labels.dart';

class CageContents extends StatelessWidget {
  const CageContents(this.view, {super.key});

  final CageView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final cage = view.cage;
    final cohort = view.cohort!;
    final density = birdsPerM2(view.birds, cage.areaM2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.cageContents),
        _Batch(view),
        FactList([
          (
            l10n.cageLabelArea,
            switch (cage.areaM2) {
              null => l10n.notFilled,
              final a => l10n.areaValue(decimalNumber(a)),
            },
          ),
          (
            l10n.cageLabelDensity,
            density == null
                ? l10n.notFilled
                : l10n.densityValue(decimalNumber(density)),
          ),
          (
            l10n.cageLabelType,
            switch (cage.type) {
              null => l10n.notFilled,
              final t => cageTypeLabel(l10n, t),
            },
          ),
          (
            l10n.cageLabelDeaths,
            switch (cohort.deaths7) {
              null => l10n.notRecorded,
              final d => l10n.birdCountValue(d),
            },
          ),
        ]),
        if (cage.note case final note?) Text(note),
        if (view.sick) ...[
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            color: colors.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.cageVetBody,
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: view.birds == 0
              ? null
              : () => context.push('/kandang/${cage.id}/move'),
          icon: const Icon(Icons.swap_horiz),
          label: Text(view.sick ? l10n.cageVetMove : l10n.cageMove),
        ),
      ],
    );
  }
}

/// The batch card, leading to the batch.
class _Batch extends StatelessWidget {
  const _Batch(this.view);

  final CageView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cohort = view.cohort!;
    final batch = cohort.summary.cohort;
    final arrived = shortDate(context, batch.arrivalDate);
    final capacity = view.cage.capacity;
    final fill = fillFraction(view.birds, capacity);
    final spread = view.cagesOfCohort > 1;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/cohorts/${batch.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(batch.name, style: Theme.of(context).textTheme.titleSmall),
              Text(switch (cohort.summary.ageWk) {
                null => l10n.flockArrived(arrived),
                final weeks => l10n.flockArrivedAge(arrived, weeks),
              }),
              const SizedBox(height: 8),
              Text(
                spread
                    ? l10n.cagePlacedBirds(view.birds)
                    : l10n.liveBirds(view.birds),
              ),
              if (spread)
                Text(l10n.cageSpread(view.cagesOfCohort, cohort.summary.live)),
              if (capacity != null) Text(l10n.cageShortCapacity(capacity)),
              if (fill != null) ...[
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: fill,
                  minHeight: 8,
                  semanticsLabel: l10n.cageFilled((fill * 100).round()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
