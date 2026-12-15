// P1 kandang (D-2): asks the farmer to give a batch its kandang.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'labels.dart';

class UnplacedCard extends StatelessWidget {
  const UnplacedCard(this.cohort, {super.key});

  final CageCohort cohort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = cohort.summary.cohort;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: ListTile(
        leading: const Icon(Icons.home_work_outlined),
        title: Text(l10n.unplacedTitle(c.name)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.unplacedArrived(
                c.startCount,
                shortDate(context, c.arrivalDate),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/cohorts/${c.id}/place'),
              child: Text(l10n.placeAction),
            ),
          ],
        ),
      ),
    );
  }
}
