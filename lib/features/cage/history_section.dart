// P1 kandang (D-2): the journey of the batch in a kandang, or what happened to
// an empty kandang.
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'batch_history.dart';
import 'cage_history.dart';
import 'cage_view.dart';
import 'fact_list.dart';

/// One line of a history: when, what and the detail.
typedef HistoryEntry = ({String date, String title, String detail});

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
        for (final entry in entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.circle, size: 12),
            title: Text(entry.title),
            subtitle: Text(
              [
                entry.date,
                if (entry.detail.isNotEmpty) entry.detail,
              ].join('\n'),
            ),
          ),
      ],
    );
  }
}
