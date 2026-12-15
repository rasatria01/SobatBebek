// P1 M1 kandang status (D-2): the stored figures of the batch, or the way to
// the vet. Nothing is worked out here.
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_tile.dart';
import 'cage_view.dart';
import 'labels.dart';
import 'state_badge.dart';
import 'status_advice_line.dart';

class CageStatus extends StatelessWidget {
  const CageStatus(
    this.view, {
    super.key,
    required this.today,
    required this.casesSaid,
  });

  final CageView view;
  final DateTime today;

  /// The screen already says that cases cannot be opened.
  final bool casesSaid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cohort = view.cohort!;
    final cohortId = cohort.summary.cohort.id;
    // No egg figures where the vet comes first.
    if (view.sick) {
      return CohortCases(cohortId, show: ShownCases.vet, saidAbove: casesSaid);
    }
    final indicator = cohort.indicator;
    final last = cohort.lastRecord;
    // Only a card that says Turun sets the figure beside an earlier one.
    final previous = view.state == CageState.turun ? cohort.previousHdp7 : null;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SectionCard(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                StateBadge(view.state),
                if (last != null)
                  Text(
                    l10n.lastRecord(switch (today.difference(last).inDays) {
                      0 => l10n.dayToday,
                      1 => l10n.dayYesterday,
                      _ => shortDate(context, last),
                    }),
                    style: text.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ),
            if (indicator?.hdp7 case final hdp7?) ...[
              Text('${percentNumber(hdp7)}%', style: text.displaySmall),
              Text(
                _caption(l10n, previous, indicator?.expected),
                style: text.bodyMedium?.copyWith(color: muted),
              ),
            ],
            if (view.state == CageState.unrated) Text(l10n.unratedBody),
            StatusAdviceLine(cohortId, status: indicator?.status),
          ],
        ),
        CohortCases(cohortId, show: ShownCases.leading, saidAbove: casesSaid),
      ],
    );
  }
}

String _caption(AppLocalizations l10n, double? previous, double? baseline) =>
    switch ((previous, baseline)) {
      (null, null) => l10n.hdp7Caption,
      (null, final b?) => l10n.hdp7Baseline(percentNumber(b)),
      (final p?, null) => l10n.hdp7Previous(percentNumber(p)),
      (final p?, final b?) => l10n.hdp7PreviousBaseline(
        percentNumber(p),
        percentNumber(b),
      ),
    };
