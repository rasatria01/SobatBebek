// P1 kandang (D-2): the state of a kandang, always as a word with an icon.
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';

String cageStateLabel(AppLocalizations l10n, CageState state) =>
    switch (state) {
      CageState.vet => l10n.caseStatusReferred,
      CageState.turun => l10n.stateTurun,
      CageState.waspada => l10n.stateWaspada,
      CageState.normal => l10n.stateNormal,
      CageState.unrated => l10n.stateUnrated,
      CageState.empty => l10n.stateEmpty,
    };

IconData cageStateIcon(CageState state) => switch (state) {
  CageState.vet => Icons.medical_services,
  CageState.turun => Icons.trending_down,
  CageState.waspada => Icons.warning_amber,
  CageState.normal => Icons.check_circle,
  CageState.unrated => Icons.help_outline,
  CageState.empty => Icons.crop_square,
};

/// Background and foreground of a state.
(Color, Color) cageStateColors(ColorScheme colors, CageState state) =>
    switch (state) {
      CageState.vet ||
      CageState.turun => (colors.errorContainer, colors.onErrorContainer),
      CageState.waspada => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      CageState.normal => (colors.primaryContainer, colors.onPrimaryContainer),
      CageState.unrated || CageState.empty => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
    };

class StateBadge extends StatelessWidget {
  const StateBadge(this.state, {super.key});

  final CageState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = cageStateColors(theme.colorScheme, state);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(cageStateIcon(state), size: 18, color: foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                cageStateLabel(AppLocalizations.of(context), state),
                style: theme.textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
