// P1 kandang (D-2): one kandang in the list.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';
import 'state_badge.dart';

class CageTile extends StatelessWidget {
  const CageTile(this.view, {super.key});

  final CageView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final flock = view.cohort?.summary.cohort.name;
    final vet = view.state == CageState.vet;
    final capacity = view.cage.capacity;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      color: vet ? colors.errorContainer : null,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(cageStateIcon(view.state)),
        title: Text(
          vet && flock != null
              ? l10n.cageAndFlock(view.cage.name, flock)
              : view.cage.name,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vet)
              Text(l10n.caseStatusReferred)
            else ...[
              if (flock != null)
                Text(l10n.flockAndCount(flock, view.birds))
              else if (capacity != null)
                Text(l10n.cageHoldsUpTo(capacity)),
              const SizedBox(height: 4),
              StateBadge(view.state),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/kandang/${view.cage.id}'),
      ),
    );
  }
}
