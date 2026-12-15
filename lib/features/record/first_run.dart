// P1 first run (D-3): what to do before there is anything to show.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../l10n/app_localizations.dart';

class FirstRun extends StatelessWidget {
  const FirstRun({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.egg_alt,
              size: 32,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),
        Text(
          l10n.cohortsEmpty,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        Text(
          l10n.firstRunBody,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        SectionCard(
          children: [
            for (final (i, step) in [
              l10n.firstRunStepBatch,
              l10n.firstRunStepPlace,
              l10n.firstRunStepRecord,
            ].indexed)
              Row(
                spacing: 12,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: i == 0
                        ? colors.primary
                        : colors.surfaceContainerHigh,
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: i == 0 ? colors.onPrimary : colors.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(step, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
          ],
        ),
        FilledButton.icon(
          onPressed: () => context.push('/new-cohort'),
          icon: const Icon(Icons.add),
          label: Text(l10n.cohortAdd),
        ),
        // A new phone starts from the backup of the old one (T1-13).
        TextButton(
          onPressed: () => context.push('/backup'),
          child: Text(l10n.restoreTitle),
        ),
      ],
    );
  }
}
