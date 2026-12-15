// P1 kandang (D-2): asks the farmer to give a batch its kandang.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'labels.dart';

class UnplacedCard extends StatelessWidget {
  const UnplacedCard(this.cohort, {super.key});

  final CageCohort cohort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onTertiaryContainer;
    final c = cohort.summary.cohort;
    return SectionCard(
      color: theme.colorScheme.tertiaryContainer,
      children: [
        Text(
          l10n.unplacedTitle(c.name),
          style: theme.textTheme.titleSmall?.copyWith(color: ink),
        ),
        Text(
          l10n.unplacedArrived(c.startCount, shortDate(context, c.arrivalDate)),
          style: theme.textTheme.bodyMedium?.copyWith(color: ink),
        ),
        FilledButton(
          onPressed: () => context.push('/cohorts/${c.id}/place'),
          child: Text(l10n.placeAction),
        ),
      ],
    );
  }
}
