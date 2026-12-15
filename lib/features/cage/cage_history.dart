// P1 kandang (D-2): who came into and left a kandang, newest first, ending with
// when it was made.
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../data/cage_store.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import 'history_section.dart';
import 'labels.dart';

List<HistoryEntry> cageEntries(BuildContext context, CageData data, Cage cage) {
  final l10n = AppLocalizations.of(context);
  final moves =
      [
        for (final m in data.moves)
          if (m.fromCageId == cage.id || m.toCageId == cage.id) m,
      ]..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });

  HistoryEntry entry(CageMove m) {
    final batch = data.cohorts[m.cohortId]?.summary.cohort;
    final out = m.fromCageId == cage.id;
    final other = out ? m.toCageId : m.fromCageId;
    final String detail;
    if (other != null) {
      final name = cageName(data.everyCage, other);
      detail = out ? l10n.historyToCage(name) : l10n.historyFromCage(name);
    } else if (out) {
      detail = l10n.historyFlockClosed;
    } else {
      detail = m.date == batch?.arrivalDate
          ? l10n.historyNewDucks
          : l10n.historyPlacedHere;
    }
    return (
      date: shortDate(context, m.date),
      now: false,
      title: out
          ? l10n.historyOut(m.birds, batch?.name ?? '')
          : l10n.historyIn(m.birds, batch?.name ?? ''),
      detail: m.reason == null ? detail : '$detail · ${m.reason}',
    );
  }

  return [
    for (final m in moves.reversed) entry(m),
    (
      date: shortDate(context, jakartaDate(cage.createdAt)),
      now: false,
      title: l10n.historyCreated,
      detail: [
        if (cage.capacity case final c?) l10n.cageHoldsUpTo(c),
        if (cage.areaM2 case final a?) l10n.areaValue(decimalNumber(a)),
      ].join(' · '),
    ),
  ];
}
