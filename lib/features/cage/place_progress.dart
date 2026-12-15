// P1 kandang (D-2): how many birds of the batch have a kandang so far.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class PlaceProgress extends StatelessWidget {
  const PlaceProgress({
    super.key,
    required this.flock,
    required this.total,
    required this.placed,
    required this.arriving,
  });

  final String flock;
  final int total, placed;

  /// A batch just arriving is counted against its arrival, another against the
  /// birds alive.
  final bool arriving;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = total - placed;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.flockAndCount(flock, total),
              style: theme.textTheme.titleSmall,
            ),
            Text(l10n.placeProgress(placed, total)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total <= 0 ? 0 : (placed / total).clamp(0, 1),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              left > 0
                  ? l10n.placeLeft(left)
                  : left == 0
                  ? l10n.placeDone
                  : arriving
                  ? l10n.placeOverArrived(-left)
                  : l10n.placeOverLive(-left),
              style: TextStyle(
                color: left == 0
                    ? theme.colorScheme.primary
                    : left > 0
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
