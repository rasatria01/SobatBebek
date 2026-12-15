// P1 kandang (D-2): the journey of a batch, oldest first, ending with where it
// is now.
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../data/record_store.dart';
import '../../domain/cage/history.dart';
import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import 'history_section.dart';
import 'labels.dart';

/// The stored moves of one batch, in the order saved.
List<Move> batchMoves(CageData data, String cohortId) => [
  for (final m in data.moves)
    if (m.cohortId == cohortId)
      (
        cohortId: m.cohortId,
        from: m.fromCageId,
        to: m.toCageId,
        birds: m.birds,
        date: m.date,
        reason: m.reason,
        merged: m.merged,
      ),
];

List<HistoryEntry> batchEntries(
  BuildContext context,
  CageData data,
  CohortSummary summary,
) {
  final l10n = AppLocalizations.of(context);
  final batch = summary.cohort;
  String name(String? id) => cageName(data.everyCage, id);
  final moves = batchMoves(data, batch.id);

  HistoryEntry entry(Journey journey) {
    final first = journey.first;
    final date = shortDate(context, first.date);
    if (first.from == null) {
      // A batch placed later did not arrive in that kandang.
      final arrived = first.date == batch.arrivalDate;
      if (journey.length == 1) {
        return (
          date: date,
          now: false,
          title: arrived
              ? l10n.historyArrived(name(first.to))
              : l10n.historyPlaced(name(first.to)),
          detail: l10n.birdCountValue(first.birds),
        );
      }
      return (
        date: date,
        now: false,
        title: arrived
            ? l10n.historyArrivedSplit(journey.length)
            : l10n.historyPlacedSplit(journey.length),
        detail: [
          for (final m in journey) l10n.historyShare(m.birds, name(m.to)),
        ].join(', '),
      );
    }
    final from = l10n.historyFrom(first.birds, name(first.from));
    return (
      date: date,
      now: false,
      title: first.to == null
          ? l10n.historyFlockClosed
          : first.merged
          ? l10n.historyMerged(name(first.to))
          : l10n.historyMoved(name(first.to)),
      detail: first.reason == null ? from : '$from · ${first.reason}',
    );
  }

  final stays = data.placements.where((p) => p.cohortId == batch.id);
  final moved = moves.any((m) => m.from != null);
  return [
    for (final journey in journeys(moves)) entry(journey),
    for (final stay in stays)
      (
        date: l10n.historyNow,
        now: true,
        title: l10n.historyNowIn(
          name(stay.cageId),
          birdsInCage(
            placed: stay.birds,
            live: summary.live,
            cagesOfCohort: stays.length,
          ),
        ),
        detail: moved
            ? l10n.historySince(
                shortDate(context, stay.since),
                data.today.difference(stay.since).inDays,
              )
            : l10n.historyNeverMoved(shortDate(context, stay.since)),
      ),
  ];
}
