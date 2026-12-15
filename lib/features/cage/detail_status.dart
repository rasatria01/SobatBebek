// P1 M1 kandang status (D-2): the stored figures of the batch, or the way to
// the vet. Nothing is worked out here.
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_tile.dart';
import 'cage_view.dart';
import 'labels.dart';
import 'state_badge.dart';

class CageStatus extends StatelessWidget {
  const CageStatus(this.view, {super.key, required this.today});

  final CageView view;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cohort = view.cohort!;
    final cohortId = cohort.summary.cohort.id;
    // No egg figures where the vet comes first.
    if (view.sick) return CohortCases(cohortId, show: ShownCases.vet);
    final indicator = cohort.indicator;
    final last = cohort.lastRecord;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StateBadge(view.state),
            if (last != null)
              Text(
                l10n.lastRecord(switch (today.difference(last).inDays) {
                  0 => l10n.dayToday,
                  1 => l10n.dayYesterday,
                  _ => shortDate(context, last),
                }),
              ),
            if (indicator?.hdp7 case final hdp7?) ...[
              const SizedBox(height: 8),
              Text('${percentNumber(hdp7)}%', style: text.headlineSmall),
              Text(switch (indicator?.expected) {
                null => l10n.hdp7Caption,
                final b => l10n.hdp7Baseline(percentNumber(b)),
              }),
            ],
            if (view.state == CageState.unrated) Text(l10n.unratedBody),
            CohortCases(cohortId, show: ShownCases.leading),
          ],
        ),
      ),
    );
  }
}
