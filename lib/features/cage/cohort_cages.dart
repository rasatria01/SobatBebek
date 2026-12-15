// P1 kandang (D-2): on a batch's screen, where it lives.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/section_card.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';
import 'providers.dart';

class CohortCages extends ConsumerWidget {
  const CohortCages(this.cohortId, {super.key});

  final String cohortId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(cageDataProvider).value;
    if (data == null) return const SizedBox.shrink();
    if (unplacedCohorts(data).any((c) => c.summary.cohort.id == cohortId)) {
      return SectionCard(
        title: l10n.unplacedShort,
        children: [
          OutlinedButton(
            onPressed: () => context.push('/cohorts/$cohortId/place'),
            child: Text(l10n.placeAction),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        // The state of a kandang is not shown here, so no vet flags are read.
        for (final v in cageViews(data, const VetFlags()))
          if (v.stay?.cohortId == cohortId)
            ListRow(
              leading: Icons.home_work_outlined,
              title: v.cage.name,
              subtitle: [
                l10n.birdCountValue(v.birds),
                if (v.cage.capacity case final c?) l10n.cageShortCapacity(c),
              ].join(' · '),
              onTap: () => context.push('/kandang/${v.cage.id}'),
            ),
      ],
    );
  }
}
