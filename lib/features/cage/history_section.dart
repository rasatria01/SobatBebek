// P1 kandang (D-2): the journey of the batch in a kandang, or what happened to
// an empty kandang.
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_title.dart';
import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'batch_history.dart';
import 'cage_history.dart';
import 'cage_view.dart';
import 'path_chips.dart';

/// One line of a history: when, what and the detail.
typedef HistoryEntry = ({String date, String title, String detail, bool now});

class CageHistory extends StatelessWidget {
  const CageHistory(this.view, this.data, {super.key});

  final CageView view;
  final CageData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final batch = view.cohort?.summary.cohort;
    final entries = batch == null
        ? cageEntries(context, data, view.cage)
        : batchEntries(context, data, view.cohort!.summary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          batch == null ? l10n.cageHistory : l10n.cageJourney(batch.name),
        ),
        const SizedBox(height: 8),
        if (batch != null) PathChips(view.cohort!.summary.cohort.id, data),
        for (final (i, entry) in entries.indexed)
          _Step(entry, last: i == entries.length - 1),
      ],
    );
  }
}

/// A dot on the line of a history, and what happened beside it.
class _Step extends StatelessWidget {
  const _Step(this.entry, {required this.last});

  final HistoryEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = entry.now;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: now ? colors.primary : colors.onSurfaceVariant,
      fontWeight: now ? FontWeight.w700 : null,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: now
                    ? colors.primaryContainer
                    : colors.surfaceContainerHigh,
                child: Icon(
                  Icons.circle,
                  size: 10,
                  color: now ? colors.onPrimaryContainer : colors.onSurface,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(width: 2, color: colors.outlineVariant),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.date, style: muted),
                  Text(entry.title, style: theme.textTheme.titleSmall),
                  if (entry.detail.isNotEmpty)
                    Text(entry.detail, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
