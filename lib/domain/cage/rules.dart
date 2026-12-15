// P1 kandang (D-2): what may live where, and the figures a kandang shows. Pure
// Dart.
import 'dart:math';

/// The batch in a kandang and the birds of it there.
typedef Occupant = ({String cohortId, int birds});

/// Why birds of a batch cannot go into a kandang.
enum TargetBlock {
  /// One kandang holds one batch.
  otherCohort,

  /// It holds the same batch, which has an open vet case: no birds are added.
  sick,
}

/// An empty kandang takes any batch, a sick one too: that is how birds are
/// separated.
TargetBlock? targetBlock({
  required String cohortId,
  required Occupant? occupant,
  required bool sick,
}) {
  if (occupant == null) return null;
  if (occupant.cohortId != cohortId) return TargetBlock.otherCohort;
  return sick ? TargetBlock.sick : null;
}

/// How many birds do not fit; a kandang of unknown capacity is never full.
int overCapacity({
  required int? capacity,
  required int present,
  required int incoming,
}) => capacity == null ? 0 : max(0, present + incoming - capacity);

/// The birds in one kandang. Deaths are recorded for a batch, not a kandang, so
/// only a batch living in one kandang has a live count there. A batch in several
/// shows what was put in each.
int birdsInCage({
  required int placed,
  required int live,
  required int cagesOfCohort,
}) => cagesOfCohort == 1 ? live : placed;

/// The most that can be moved out of a kandang: never more than are alive.
int movable({required int inCage, required int live}) =>
    max(0, min(inCage, live));

/// Null without a known area.
double? birdsPerM2(int birds, double? areaM2) =>
    areaM2 == null || areaM2 <= 0 ? null : birds / areaM2;

/// How full, 0 to 1; null without a known capacity.
double? fillFraction(int birds, int? capacity) =>
    capacity == null || capacity <= 0 ? null : min(1, birds / capacity);

/// Why a placement of a whole batch cannot be saved.
enum SplitProblem { nothing, short, tooMany }

/// Every live bird gets a kandang, no more and no less.
SplitProblem? splitProblem(int live, Iterable<int> shares) {
  if (live <= 0) return SplitProblem.nothing;
  final placed = shares.fold(0, (a, b) => a + b);
  if (placed < live) return SplitProblem.short;
  return placed > live ? SplitProblem.tooMany : null;
}

/// What a kandang holds after [moved] birds come into it, beside the [there] of
/// the same batch already in it. A batch left in one kandang shows all its live
/// birds there; parts coming together hold no more than are alive. [stays] is
/// the number of kandang of the batch before the move.
int birdsAfterMove({
  required int there,
  required int moved,
  required int live,
  required int stays,
  required bool emptiesSource,
  required bool merges,
}) {
  final left = stays - (emptiesSource ? 1 : 0) + (merges ? 0 : 1);
  return left == 1 ? live : min(there + moved, live);
}

/// The first day a kandang can take [cohortId]: the last day another batch left
/// it. [departures] are the moves out of that kandang. Null if none did.
DateTime? freeFrom(
  Iterable<({String cohortId, DateTime date})> departures,
  String cohortId,
) => departures
    .where((d) => d.cohortId != cohortId)
    .map((d) => d.date)
    .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
