// P1 kandang (D-2): an empty kandang and the way to fill it.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../domain/cage/rules.dart';
import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';
import 'fact_list.dart';
import 'labels.dart';
import 'state_badge.dart';

class CageEmpty extends StatelessWidget {
  const CageEmpty(this.view, this.data, {super.key});

  final CageView view;
  final CageData data;

  /// A batch without a kandang is placed; with none, a new one is made. With
  /// several, the farmer says which.
  Future<void> _fill(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final unplaced = unplacedCohorts(data);
    String route(CageCohort c) => '/cohorts/${c.summary.cohort.id}/place';
    if (unplaced.length < 2) {
      context.push(unplaced.isEmpty ? '/new-cohort' : route(unplaced.single));
      return;
    }
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.cagePlaceDucks),
        children: [
          for (final c in unplaced)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, route(c)),
              child: Text(c.summary.cohort.name),
            ),
        ],
      ),
    );
    if (picked != null && context.mounted) context.push(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cage = view.cage;
    final left = data.moves
        .where((m) => m.fromCageId == cage.id)
        .map((m) => m.date)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    final capacity = cage.capacity;
    final full = capacity == null ? null : birdsPerM2(capacity, cage.areaM2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StateBadge(CageState.empty),
                if (left != null)
                  Text(l10n.cageEmptySince(shortDate(context, left))),
                const SizedBox(height: 8),
                Text(l10n.cageEmptyTitle, style: text.titleMedium),
                if (capacity != null) Text(l10n.cageHoldsUpTo(capacity)),
                Text(l10n.cageEmptyBody),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _fill(context),
                  child: Text(l10n.cagePlaceDucks),
                ),
              ],
            ),
          ),
        ),
        SectionTitle(l10n.cageAbout),
        FactList([
          (
            l10n.cageLabelCapacity,
            capacity == null ? l10n.notFilled : l10n.birdCountValue(capacity),
          ),
          (
            l10n.cageLabelArea,
            switch (cage.areaM2) {
              null => l10n.notFilled,
              final a => l10n.areaValue(decimalNumber(a)),
            },
          ),
          (
            l10n.cageLabelType,
            switch (cage.type) {
              null => l10n.notFilled,
              final t => cageTypeLabel(l10n, t),
            },
          ),
          if (full != null)
            (l10n.cageLabelIfFull, l10n.densityValue(decimalNumber(full))),
        ]),
        if (cage.note case final note?) Text(note),
      ],
    );
  }
}
