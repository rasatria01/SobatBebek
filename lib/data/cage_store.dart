// P1 kandang (D-2): the reads and writes of kandang, placements and moves. No
// write here changes a bird count: a batch keeps its birds wherever they live.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/cage/rules.dart';
import '../domain/cage/rules.dart' as rules;
import '../domain/indicators/previous.dart';
import '../domain/record_types.dart';
import 'database.dart';
import 'record_store.dart';

/// What the farmer types about a kandang; null is not given.
typedef CageFields = ({
  String name,
  int? capacity,
  double? areaM2,
  CageType? type,
  String? note,
});

/// Birds of a batch for one kandang: an existing one ([cageId]) or one made
/// with the placement ([create]).
typedef CageShare = ({String? cageId, CageFields? create, int birds});

/// A batch about to be made and placed.
typedef NewCohort = ({
  String name,
  String breedId,
  DateTime arrivalDate,
  int? ageAtArrivalWk,
  int startCount,
});

/// A batch with what its kandang show.
typedef CageCohort = ({
  CohortSummary summary,
  IndicatorDay? indicator, // the latest stored
  DateTime? lastRecord, // the latest day the farmer logged
  double? previousHdp7, // hdp7 on the recorded day before lastRecord
  int? deaths7, // over the last 7 days; null if none was entered
});

typedef CageData = ({
  List<Cage> cages, // the ones in use, in the order made
  Map<String, Cage> everyCage, // deleted ones too, for history
  List<Placement> placements,
  List<CageMove> moves, // in the order saved
  Map<String, CageCohort> cohorts,
  DateTime today,
});

extension CageDepartures on CageData {
  /// See the rule of the same name; [freeFrom] of one kandang.
  DateTime? freeFrom(String cageId, String cohortId) => rules.freeFrom([
    for (final m in moves)
      if (m.fromCageId == cageId) (cohortId: m.cohortId, date: m.date),
  ], cohortId);
}

class CageStore {
  CageStore(this._db, this._records);

  final AppDatabase _db;
  final RecordStore _records;

  Future<CageData> read() => _db.transaction(() async {
    final today = _records.today;
    final weekAgo = today.subtract(const Duration(days: 6));
    final cohorts = <String, CageCohort>{};
    for (final summary in await _records.summaries()) {
      final id = summary.cohort.id;
      final indicators = await _db.indicatorDao.forCohort(id, to: today);
      final records = await _db.dailyRecordDao.forCohort(id, to: today);
      final deaths = [
        for (final r in records)
          if (!r.date.isBefore(weekAgo)) ?r.deaths,
      ];
      final recorded = [
        for (final r in records)
          if (hasDayData(r)) r.date,
      ];
      cohorts[id] = (
        summary: summary,
        indicator: indicators.lastOrNull,
        lastRecord: recorded.lastOrNull,
        previousHdp7: recorded.isEmpty
            ? null
            : previousHdp7(
                lastRecord: recorded.last,
                recorded: recorded,
                hdp7: [
                  for (final i in indicators) (date: i.date, hdp7: i.hdp7),
                ],
              ),
        deaths7: deaths.isEmpty ? null : deaths.fold<int>(0, (a, b) => a + b),
      );
    }
    return (
      cages: await _db.cageDao.all(),
      everyCage: {for (final c in await _db.select(_db.cages).get()) c.id: c},
      placements: await _db.placementDao.all(),
      moves: await _db.cageMoveDao.all(),
      cohorts: cohorts,
      today: today,
    );
  });

  Future<String> add(CageFields fields) =>
      _db.cageDao.add(_row(fields).copyWith(farmId: Value(_records.farmId)));

  /// The capacity cannot be made smaller than what lives there.
  Future<void> update(String id, CageFields fields) =>
      _db.transaction(() async {
        final here = await _occupant(id);
        final capacity = fields.capacity;
        if (here != null && capacity != null && capacity < here.birds) {
          throw StateError('capacity below the birds in the kandang');
        }
        await _db.cageDao.edit(id, _row(fields));
      });

  /// Only an empty kandang; its moves stay as history.
  Future<void> delete(String id) => _db.transaction(() async {
    if (await _placementIn(id) != null) {
      throw StateError('the kandang is not empty');
    }
    await _db.cageDao.softDelete(id);
  });

  /// Gives an unplaced batch its kandang: every live bird, in one transaction.
  /// [sick] are the batches with an open vet case.
  Future<void> place(
    String cohortId,
    List<CageShare> shares, {
    required DateTime date,
    Set<String> sick = const {},
  }) => _db.transaction(() async {
    final cohort = (await _records.summaries()).firstWhere(
      (s) => s.cohort.id == cohortId,
    );
    if (cohort.cohort.closedAt != null) throw StateError('cohort is closed');
    if ((await _placementsOf(cohortId)).isNotEmpty) {
      throw StateError('cohort already has a kandang');
    }
    final used = [
      for (final s in shares)
        if (s.birds > 0) s,
    ];
    if (splitProblem(cohort.live, [for (final s in used) s.birds]) != null) {
      throw ArgumentError('the shares are not the birds of the batch');
    }
    _checkDate(date, from: cohort.cohort.arrivalDate);
    for (final share in used) {
      final cageId = share.cageId ?? await add(share.create!);
      await _checkTarget(cageId, cohortId, share.birds, sick, date);
      // A kandang taken twice in one list is refused by the index.
      await _occupy(cageId, cohortId, share.birds, date);
      await _log(cohortId, to: cageId, birds: share.birds, date: date);
    }
  });

  /// Makes a batch and places it, or does neither.
  Future<String> placeNew(NewCohort draft, List<CageShare> shares) =>
      _db.transaction(() async {
        final id = await _records.createCohort(
          name: draft.name,
          breedId: draft.breedId,
          arrivalDate: draft.arrivalDate,
          ageAtArrivalWk: draft.ageAtArrivalWk,
          startCount: draft.startCount,
        );
        await place(id, shares, date: draft.arrivalDate);
        return id;
      });

  /// Moves [birds] of a batch to another kandang; null moves all that are in
  /// [fromCageId]. Also marks the day in the batch's event log.
  Future<void> move({
    required String fromCageId,
    required String toCageId,
    required DateTime date,
    int? birds,
    String? reason,
    Set<String> sick = const {},
  }) => _db.transaction(() async {
    if (fromCageId == toCageId) throw ArgumentError('needs another kandang');
    final source = await _placementIn(fromCageId);
    if (source == null) throw StateError('the kandang is empty');
    final cohortId = source.cohortId;
    final cohort = (await _records.summaries()).firstWhere(
      (s) => s.cohort.id == cohortId,
    );
    final stays = await _placementsOf(cohortId);
    final inSource = birdsInCage(
      placed: source.birds,
      live: cohort.live,
      cagesOfCohort: stays.length,
    );
    final most = movable(inCage: inSource, live: cohort.live);
    final moved = birds ?? most;
    if (moved <= 0 || moved > most) {
      throw ArgumentError.value(birds, 'birds', 'not in the kandang');
    }
    // All that could be offered leaves no one behind, whatever was put there.
    final all = moved == most;
    _checkDate(date, from: source.since);

    final target = await _placementIn(toCageId);
    final there = target == null
        ? 0
        : birdsInCage(
            placed: target.birds,
            live: cohort.live,
            cagesOfCohort: stays.length,
          );
    final held = birdsAfterMove(
      there: there,
      moved: moved,
      live: cohort.live,
      stays: stays.length,
      emptiesSource: all,
      merges: target != null,
    );
    await _checkTarget(toCageId, cohortId, held, sick, date);
    if (all) {
      await _db.placementDao.softDelete(source.id);
    } else {
      await _setBirds(source.id, most - moved);
    }
    if (target == null) {
      await _occupy(toCageId, cohortId, held, date);
    } else {
      await _setBirds(target.id, held);
    }
    final why = reason?.trim();
    final note = why == null || why.isEmpty ? null : why;
    await _log(
      cohortId,
      from: fromCageId,
      to: toCageId,
      birds: moved,
      date: date,
      reason: note,
      merged: target != null,
    );
    await _db.eventDao.add(
      EventsCompanion(
        farmId: Value(_records.farmId),
        cohortId: Value(cohortId),
        date: Value(date),
        type: const Value(EventType.kandangMove),
        detailsJson: Value(
          jsonEncode({
            'count': moved,
            'from_cage_id': fromCageId,
            'to_cage_id': toCageId,
            'note': ?note,
          }),
        ),
      ),
    );
  });

  /// Empties the kandang of a batch that is being closed.
  Future<void> vacate(String cohortId) => _db.transaction(() async {
    final stays = await _placementsOf(cohortId);
    if (stays.isEmpty) return;
    final live = (await _records.summaries())
        .firstWhere((s) => s.cohort.id == cohortId)
        .live;
    // No more birds leave than are alive, however they were shared out.
    var left = live;
    for (final stay in stays) {
      final out = movable(
        inCage: birdsInCage(
          placed: stay.birds,
          live: left,
          cagesOfCohort: stays.length,
        ),
        live: left,
      );
      left -= out;
      await _db.placementDao.softDelete(stay.id);
      await _log(cohortId, from: stay.cageId, birds: out, date: _records.today);
    }
  });

  CagesCompanion _row(CageFields f) {
    final name = f.name.trim();
    if (name.isEmpty) throw ArgumentError('a kandang needs a name');
    final note = f.note?.trim();
    return CagesCompanion(
      name: Value(name),
      capacity: Value(f.capacity),
      areaM2: Value(f.areaM2),
      type: Value(f.type),
      note: Value(note == null || note.isEmpty ? null : note),
    );
  }

  Future<Placement?> _placementIn(String cageId) =>
      (_db.placementDao.selectLive()..where((t) => t.cageId.equals(cageId)))
          .getSingleOrNull();

  Future<List<Placement>> _placementsOf(String cohortId) =>
      (_db.placementDao.selectLive()..where((t) => t.cohortId.equals(cohortId)))
          .get();

  /// The batch in a kandang and its birds there.
  Future<Occupant?> _occupant(String cageId) async {
    final here = await _placementIn(cageId);
    if (here == null) return null;
    final live = (await _records.summaries())
        .firstWhere((s) => s.cohort.id == here.cohortId)
        .live;
    return (
      cohortId: here.cohortId,
      birds: birdsInCage(
        placed: here.birds,
        live: live,
        cagesOfCohort: (await _placementsOf(here.cohortId)).length,
      ),
    );
  }

  /// [held] is what the kandang would hold of the batch afterwards.
  Future<void> _checkTarget(
    String cageId,
    String cohortId,
    int held,
    Set<String> sick,
    DateTime date,
  ) async {
    final cage = await _db.cageDao.byId(cageId);
    if (cage == null) throw StateError('no kandang $cageId');
    final block = targetBlock(
      cohortId: cohortId,
      occupant: await _occupant(cageId),
      sick: sick.contains(cohortId),
    );
    if (block != null) throw StateError('kandang refused: ${block.name}');
    if (overCapacity(capacity: cage.capacity, present: 0, incoming: held) > 0) {
      throw StateError('the birds do not fit');
    }
    final departed =
        await (_db.cageMoveDao.selectLive()
              ..where((t) => t.fromCageId.equals(cageId)))
            .get();
    final free = freeFrom([
      for (final m in departed) (cohortId: m.cohortId, date: m.date),
    ], cohortId);
    // Two batches never share a kandang, also not in the history.
    if (free != null && date.isBefore(free)) {
      throw StateError('another batch was still there on that day');
    }
  }

  void _checkDate(DateTime date, {required DateTime from}) {
    if (date.isBefore(from) || date.isAfter(_records.today)) {
      throw ArgumentError.value(date, 'date', 'outside the stay');
    }
  }

  Future<void> _occupy(
    String cageId,
    String cohortId,
    int birds,
    DateTime date,
  ) => _db.placementDao.add(
    PlacementsCompanion(
      farmId: Value(_records.farmId),
      cageId: Value(cageId),
      cohortId: Value(cohortId),
      birds: Value(birds),
      since: Value(date),
    ),
  );

  Future<void> _setBirds(String placementId, int birds) => _db.placementDao
      .edit(placementId, PlacementsCompanion(birds: Value(birds)));

  Future<void> _log(
    String cohortId, {
    String? from,
    String? to,
    required int birds,
    required DateTime date,
    String? reason,
    bool merged = false,
  }) => _db.cageMoveDao.add(
    CageMovesCompanion(
      farmId: Value(_records.farmId),
      cohortId: Value(cohortId),
      fromCageId: Value(from),
      toCageId: Value(to),
      birds: Value(birds),
      date: Value(date),
      reason: Value(reason),
      merged: Value(merged),
    ),
  );
}
