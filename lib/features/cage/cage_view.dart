// P1 kandang (D-2): one kandang as the screens show it.
import '../../data/cage_store.dart';
import '../../data/database.dart';
import '../../domain/cage/rules.dart';
import '../../domain/cage/state.dart';
import 'providers.dart';

typedef CageView = ({
  Cage cage,
  Placement? stay, // null when empty
  CageCohort? cohort,
  int birds, // of the batch, in this kandang
  int cagesOfCohort,
  bool sick,
  CageState state,
});

/// The kandang in use, most urgent first and by name within a state.
List<CageView> cageViews(CageData data, VetFlags flags) {
  CageView view(Cage cage) {
    final stay = data.placements.where((p) => p.cageId == cage.id).firstOrNull;
    final cohort = data.cohorts[stay?.cohortId];
    final cages = data.placements
        .where((p) => p.cohortId == stay?.cohortId)
        .length;
    final sick = stay != null && flags.covers(stay.cohortId);
    return (
      cage: cage,
      stay: stay,
      cohort: cohort,
      birds: stay == null || cohort == null
          ? 0
          : birdsInCage(
              placed: stay.birds,
              live: cohort.summary.live,
              cagesOfCohort: cages,
            ),
      cagesOfCohort: cages,
      sick: sick,
      state: cageState(
        occupied: stay != null,
        sick: sick,
        status: cohort?.indicator?.status,
      ),
    );
  }

  return data.cages.map(view).toList()..sort((a, b) {
    final byState = a.state.index.compareTo(b.state.index);
    return byState != 0 ? byState : a.cage.name.compareTo(b.cage.name);
  });
}

/// Open batches that have birds and no kandang yet, in the order made.
/// The names of the kandang a batch lives in, in order.
List<String> cageNamesOf(List<CageView> views, String cohortId) => [
  for (final v in views)
    if (v.stay?.cohortId == cohortId) v.cage.name,
]..sort();

List<CageCohort> unplacedCohorts(CageData data) => [
  for (final c in data.cohorts.values)
    if (c.summary.cohort.closedAt == null &&
        c.summary.live > 0 &&
        !data.placements.any((p) => p.cohortId == c.summary.cohort.id))
      c,
];
