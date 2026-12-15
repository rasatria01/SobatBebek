// P1 kandang (D-2): on a batch's screen, where it lives.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      return Card(
        margin: const EdgeInsets.only(top: 12),
        child: ListTile(
          title: Text(l10n.unplacedShort),
          subtitle: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.push('/cohorts/$cohortId/place'),
              child: Text(l10n.placeAction),
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        // The state of a kandang is not shown here, so no vet flags are read.
        for (final v in cageViews(data, const VetFlags()))
          if (v.stay?.cohortId == cohortId)
            Card(
              margin: const EdgeInsets.only(top: 12),
              child: ListTile(
                leading: const Icon(Icons.home_work_outlined),
                title: Text(v.cage.name),
                subtitle: Text(
                  [
                    l10n.birdCountValue(v.birds),
                    if (v.cage.capacity case final c?)
                      l10n.cageShortCapacity(c),
                  ].join(' · '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/kandang/${v.cage.id}'),
              ),
            ),
      ],
    );
  }
}
