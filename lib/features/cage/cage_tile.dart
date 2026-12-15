// P1 kandang (D-2): one kandang in the list.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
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
    final flock = view.cohort?.summary.cohort.name;
    final vet = view.state == CageState.vet;
    final capacity = view.cage.capacity;
    return ListRow(
      vet: vet,
      leading: vet ? Icons.medical_services : null,
      title: vet && flock != null
          ? l10n.cageAndFlock(view.cage.name, flock)
          : view.cage.name,
      subtitle: vet
          ? l10n.caseStatusReferred
          : flock != null
          ? l10n.flockAndCount(flock, view.birds)
          : capacity != null
          ? l10n.cageHoldsUpTo(capacity)
          : null,
      badge: vet ? null : StateBadge(view.state),
      onTap: () => context.push('/kandang/${view.cage.id}'),
    );
  }
}
