// P1 data side (D-01, D-02, D-03, P-01): the writes behind the entry screens.
//
// daily_record is the only ledger of bird movements. Events are never counted:
// "birds added" and "moved" write the number into added or culls of that day in
// the same transaction, and the event row is only the marker. The day form
// shows those totals, so saving it replaces them and never adds them twice.
//
// live_start is stored, so every write here rewrites it on all of the cohort's
// records.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/clock.dart';
import '../domain/indicators/entry_checks.dart';
import '../domain/indicators/indicators.dart';
import '../domain/record_types.dart';
import 'cage_store.dart';
import 'database.dart';
import 'params/param_content.dart';
import 'params/param_store.dart';

/// The typed values of one day; null is unobserved, never 0.
typedef DayValues = ({
  int? eggsWhole,
  int? eggsCracked,
  double? feedKg,
  int? deaths,
  int? culls,
  int? added,
  String? note,
});

typedef CohortSummary = ({
  Cohort cohort,
  int live, // after every movement recorded up to today
  int? ageWk,
  bool recordedToday,
});

typedef DayData = ({
  Cohort cohort,
  DateTime date,
  int liveStart,
  DailyRecord? record,
  double? feedYesterday,
});

/// What a bird event would collide with on its day.
typedef BirdCheck = ({
  int alreadyIn, // added already recorded at the receiving cohort
  int alreadyOut, // culls already recorded at the sending cohort
  bool overLive, // the sending cohort would go below zero, then or later
});

/// What adding a batch of past days would run into.
typedef DaysCheck = ({
  Set<DateTime> outside, // not within the cohort's life
  Set<DateTime> taken, // already holding a record
  // The entry warnings of the other days, with the live count they refer to.
  Map<DateTime, ({int liveStart, List<EntryWarning> warnings})> warnings,
});

/// True once the day itself was logged; a row holding only the bird movements
/// written by an event does not count.
bool hasDayData(DailyRecord? r) =>
    r != null &&
    (r.eggsWhole != null ||
        r.eggsCracked != null ||
        r.feedKg != null ||
        r.deaths != null);

/// In daily_record.flags: only events have written this row, the day form never
/// has. A save of the form replaces the flags and so removes it. Not a warning.
const eventOnlyFlag = 'event_only';

List<String> _flags(DailyRecord r) =>
    (jsonDecode(r.flags) as List).cast<String>();

/// The warnings the farmer confirmed on this day.
List<String> confirmedFlags(DailyRecord r) => [
  for (final f in _flags(r))
    if (f != eventOnlyFlag) f,
];

/// True while the day form has never been saved for this date, so it may still
/// offer defaults. A saved day keeps its empty fields empty.
bool takesDefaults(DailyRecord? r) =>
    r == null || _flags(r).contains(eventOnlyFlag);

/// A stored record as the indicators read it.
DayInput dayInput(DailyRecord r) => (
  date: r.date,
  eggsWhole: r.eggsWhole,
  eggsCracked: r.eggsCracked,
  feedKg: r.feedKg,
  deaths: r.deaths,
  culls: r.culls,
  added: r.added,
);

/// Birds in minus birds out; a null count moves none.
int _net(int? added, int? deaths, int? culls) =>
    (added ?? 0) - (deaths ?? 0) - (culls ?? 0);

const _day = Duration(days: 1);

class RecordStore {
  RecordStore(this._db, {required this.farmId});

  final AppDatabase _db;
  final String farmId;

  late final _params = ParamStore(_db, farmId: farmId);

  /// The kandang of the same farm (D-2).
  late final cages = CageStore(_db, this);

  DateTime get today => _db.clock.today();

  Future<ThresholdsContent> thresholds() async =>
      (await _params.active(ParamKind.thresholds))!.content
          as ThresholdsContent;

  /// Breed profile names of the active curves, by profile id.
  Future<Map<String, String>> breeds() async {
    final content =
        (await _params.active(ParamKind.curves))!.content as CurvesContent;
    return {for (final c in content.profiles.values) c.id: c.name};
  }

  Future<String> createCohort({
    required String name,
    required String breedId,
    required DateTime arrivalDate,
    required int? ageAtArrivalWk,
    required int startCount,
  }) => _db.transaction(() async {
    if (name.trim().isEmpty || arrivalDate.isAfter(today)) {
      throw ArgumentError('a cohort needs a name and a past arrival date');
    }
    return _db.cohortDao.add(
      CohortsCompanion(
        farmId: Value(farmId),
        name: Value(name.trim()),
        breedProfileId: Value(await _breedProfile(breedId)),
        arrivalDate: Value(arrivalDate),
        ageAtArrivalWk: Value(ageAtArrivalWk),
        startCount: Value(startCount),
      ),
    );
  });

  /// The breed_profile row holding the active curve [breedId], added if needed.
  Future<String> _breedProfile(String breedId) async {
    final active = (await _params.active(ParamKind.curves))!;
    final profiles = (jsonDecode(active.row.json) as Map)['profiles'] as List;
    final profile = profiles.cast<Map>().firstWhere((p) => p['id'] == breedId);
    final curve = jsonEncode(profile);
    for (final row in await _db.breedProfileDao.all()) {
      if (row.curveJson == curve) return row.id;
    }
    return _db.breedProfileDao.add(
      BreedProfilesCompanion(
        farmId: Value(farmId),
        name: Value(profile['name'] as String),
        curveJson: Value(curve),
      ),
    );
  }

  /// Closing also empties the cohort's kandang.
  Future<void> closeCohort(String cohortId) => _db.transaction(() async {
    await cages.vacate(cohortId);
    await _db.cohortDao.edit(
      cohortId,
      CohortsCompanion(closedAt: Value(_db.clock.nowUtc())),
    );
  });

  Future<Cohort> cohort(String id) async =>
      await _db.cohortDao.byId(id) ?? (throw StateError('no cohort $id'));

  /// The last date a cohort can have an entry.
  DateTime lastDay(Cohort c) {
    final closed = c.closedAt;
    if (closed == null) return today;
    final date = jakartaDate(closed);
    return date.isBefore(today) ? date : today;
  }

  /// Every cohort, closed ones included, in creation order.
  Future<List<CohortSummary>> summaries() async {
    final params = (await thresholds()).indicators;
    final result = <CohortSummary>[];
    for (final c in await _db.cohortDao.all()) {
      final records = await _db.dailyRecordDao.forCohort(c.id);
      // The live count at the start of the next day is the count now. The
      // phone's clock may have been set back to before the arrival.
      final last = lastDay(c);
      final end = last.isBefore(c.arrivalDate) ? c.arrivalDate : last;
      final days = _ledger(c, records, end.add(_day), params);
      result.add((
        cohort: c,
        live: days.last.liveStart,
        ageWk: days[days.length - 2].ageWk,
        recordedToday: records.any((r) => r.date == today && hasDayData(r)),
      ));
    }
    return result;
  }

  Future<DayData> day(String cohortId, DateTime date) async {
    final c = await cohort(cohortId);
    _checkDate(c, date);
    final records = await _db.dailyRecordDao.forCohort(c.id);
    DailyRecord? on(DateTime d) =>
        records.where((r) => r.date == d).firstOrNull;
    final params = (await thresholds()).indicators;
    return (
      cohort: c,
      date: date,
      liveStart: _ledger(c, records, date, params).last.liveStart,
      record: on(date),
      feedYesterday: on(date.subtract(_day))?.feedKg,
    );
  }

  /// Replaces the day's values; [flags] are the warnings the farmer confirmed.
  Future<void> saveDay(
    String cohortId,
    DateTime date,
    DayValues values, {
    Iterable<String> flags = const [],
  }) => _db.transaction(() async {
    final c = await _openCohort(cohortId, date);
    await _db.dailyRecordDao.save(_dayRow(c, date, values, flags));
    await _rewriteLiveStart(c);
  });

  DailyRecordsCompanion _dayRow(
    Cohort c,
    DateTime date,
    DayValues values,
    Iterable<String> flags,
  ) => DailyRecordsCompanion(
    farmId: Value(farmId),
    cohortId: Value(c.id),
    date: Value(date),
    liveStart: Value(c.startCount), // rewritten after the write
    eggsWhole: Value(values.eggsWhole),
    eggsCracked: Value(values.eggsCracked),
    feedKg: Value(values.feedKg),
    deaths: Value(values.deaths),
    culls: Value(values.culls),
    added: Value(values.added),
    note: Value(values.note),
    flags: Value(jsonEncode([...flags])),
  );

  /// Checks [days], none saved yet, against the cohort's life and records.
  Future<DaysCheck> checkDays(
    String cohortId,
    Map<DateTime, DayValues> days,
  ) async {
    final c = await cohort(cohortId);
    final records = await _db.dailyRecordDao.forCohort(c.id);
    final params = await thresholds();
    final outside = {
      for (final d in days.keys)
        if (!_inLife(c, d)) d,
    };
    final taken = {
      for (final r in records)
        if (days.containsKey(r.date)) r.date,
    };
    final fresh = {
      for (final MapEntry(:key, :value) in days.entries)
        if (!outside.contains(key) && !taken.contains(key)) key: value,
    };
    Map<DateTime, int> liveStarts(Map<DateTime, DayValues> extra) => {
      for (final d in _ledger(
        c,
        records,
        lastDay(c),
        params.indicators,
        extra: extra,
      ))
        d.date: d.liveStart,
    };
    final before = liveStarts(const {});
    final live = liveStarts(fresh);
    final found = {
      for (final MapEntry(key: date, value: v) in fresh.entries)
        date: checkDay(
          liveStart: live[date]!,
          params: params.entry,
          eggsWhole: v.eggsWhole,
          eggsCracked: v.eggsCracked,
          feedKg: v.feedKg,
          deaths: v.deaths,
          culls: v.culls,
          added: v.added,
        ),
    };
    // As with [dayOverdraws]: birds taken out earlier can leave a day already
    // stored short. The last new day before it that takes birds out is warned.
    for (final r in records) {
      final start = live[r.date];
      final net = _net(r.added, r.deaths, r.culls);
      if (start == null || start + net >= 0 || before[r.date]! + net < 0) {
        continue;
      }
      final causes = [
        for (final MapEntry(:key, value: v) in fresh.entries)
          if (key.isBefore(r.date) && _net(v.added, v.deaths, v.culls) < 0) key,
      ]..sort();
      if (causes.isEmpty) continue;
      final warnings = found[causes.last]!;
      if (!warnings.contains(EntryWarning.deathsOverLive) &&
          !warnings.contains(EntryWarning.cullsOverLive)) {
        warnings.add(EntryWarning.cullsOverLive);
      }
    }
    return (
      outside: outside,
      taken: taken,
      warnings: {
        for (final MapEntry(:key, :value) in found.entries)
          if (value.isNotEmpty) key: (liveStart: live[key]!, warnings: value),
      },
    );
  }

  /// Adds past days in one transaction, all or none. It never replaces a
  /// record: a day that has one, or lies outside the cohort's life, fails the
  /// whole batch. The warnings of each day are stored as its confirmed flags.
  Future<void> addDays(String cohortId, Map<DateTime, DayValues> days) =>
      _db.transaction(() async {
        final c = await cohort(cohortId);
        if (c.closedAt != null) throw StateError('cohort $cohortId is closed');
        final check = await checkDays(cohortId, days);
        if (check.outside.isNotEmpty || check.taken.isNotEmpty) {
          throw StateError('some days cannot be added');
        }
        for (final MapEntry(key: date, value: v) in days.entries) {
          final warnings = check.warnings[date]?.warnings ?? const [];
          // An insert, not a save: it cannot overwrite.
          await _db.dailyRecordDao.add(
            _dayRow(c, date, v, warnings.map((w) => w.code)),
          );
        }
        await _rewriteLiveStart(c);
      });

  /// True if saving [values] takes more birds out of [date] than the stored
  /// row did, and the live count would then go below zero.
  Future<bool> dayOverdraws(
    String cohortId,
    DateTime date,
    DayValues values,
  ) async {
    final r = await _db.dailyRecordDao.forDay(cohortId, date);
    final net = _net(values.added, values.deaths, values.culls);
    return net < _net(r?.added, r?.deaths, r?.culls) &&
        await _belowZero(cohortId, date, net);
  }

  /// True if, with [net] birds moved on [date], the live count would go below
  /// zero on that day or on a later recorded one.
  Future<bool> _belowZero(String cohortId, DateTime date, int net) async {
    final c = await cohort(cohortId);
    final records = await _db.dailyRecordDao.forCohort(c.id);
    final params = (await thresholds()).indicators;
    var live = _ledger(c, records, date, params).last.liveStart + net;
    for (final r in records.where((r) => r.date.isAfter(date))) {
      if (live < 0) break;
      live += _net(r.added, r.deaths, r.culls);
    }
    return live < 0;
  }

  /// The cohort's events and farm-wide ones, oldest first.
  Future<List<FarmEvent>> events(String cohortId) =>
      _db.eventDao.forCohort(cohortId);

  /// For [EventType.birdsAdded] and [EventType.moved] only.
  Future<BirdCheck> checkBirds({
    required EventType type,
    required String cohortId,
    required DateTime date,
    required int count,
    String? toCohortId,
  }) async {
    final from = await day(cohortId, date);
    final r = from.record;
    if (type == EventType.birdsAdded) {
      return (alreadyIn: r?.added ?? 0, alreadyOut: 0, overLive: false);
    }
    final to = await day(toCohortId!, date);
    return (
      alreadyIn: to.record?.added ?? 0,
      alreadyOut: r?.culls ?? 0,
      overLive: await _belowZero(
        cohortId,
        date,
        _net(r?.added, r?.deaths, r?.culls) - count,
      ),
    );
  }

  /// Logs an event. [count] is required for birds added and moved, and
  /// [toCohortId] for moved; [flags] go on the sending day of a move.
  Future<void> addEvent({
    required String cohortId,
    required DateTime date,
    required EventType type,
    int? count,
    String? toCohortId,
    String? note,
    Iterable<String> flags = const [],
  }) => _db.transaction(() async {
    final c = await _openCohort(cohortId, date);
    Future<void> log(Cohort of, [Map<String, Object> details = const {}]) {
      final all = {...details, 'note': ?note};
      return _db.eventDao.add(
        EventsCompanion(
          farmId: Value(farmId),
          cohortId: Value(of.id),
          date: Value(date),
          type: Value(type),
          detailsJson: Value(all.isEmpty ? null : jsonEncode(all)),
        ),
      );
    }

    if (type != EventType.birdsAdded && type != EventType.moved) {
      await log(c);
      return;
    }
    if (count == null || count <= 0) {
      throw ArgumentError.value(count, 'count', 'needs a number of birds');
    }
    if (type == EventType.birdsAdded) {
      await _addBirds(c, date, added: count);
      await log(c, {'count': count});
      return;
    }
    if (toCohortId == null || toCohortId == cohortId) {
      throw ArgumentError.value(toCohortId, 'toCohortId', 'needs another one');
    }
    final to = await _openCohort(toCohortId, date);
    await _addBirds(c, date, culls: count, flags: flags);
    await _addBirds(to, date, added: count);
    await log(c, {'count': count, 'to_cohort_id': to.id});
    await log(to, {'count': count, 'from_cohort_id': c.id});
  });

  /// Adds movements on top of the day's record, creating it if needed; its
  /// other values stay as they are (unobserved on a new row).
  Future<void> _addBirds(
    Cohort c,
    DateTime date, {
    int? added,
    int? culls,
    Iterable<String> flags = const [],
  }) async {
    final old = await _db.dailyRecordDao.forDay(c.id, date);
    await _db.dailyRecordDao.save(
      DailyRecordsCompanion(
        farmId: Value(farmId),
        cohortId: Value(c.id),
        date: Value(date),
        liveStart: Value(old?.liveStart ?? c.startCount), // rewritten below
        added: added == null
            ? const Value.absent()
            : Value((old?.added ?? 0) + added),
        culls: culls == null
            ? const Value.absent()
            : Value((old?.culls ?? 0) + culls),
        flags: Value(
          jsonEncode([
            ...{
              ...old == null ? [eventOnlyFlag] : _flags(old),
              ...flags,
            },
          ]),
        ),
      ),
    );
    await _rewriteLiveStart(c);
  }

  Future<void> _rewriteLiveStart(Cohort c) async {
    final records = await _db.dailyRecordDao.forCohort(c.id);
    if (records.isEmpty) return;
    final params = (await thresholds()).indicators;
    final last = records.last.date.isAfter(today) ? records.last.date : today;
    final live = {
      for (final d in _ledger(c, records, last, params)) d.date: d.liveStart,
    };
    for (final r in records) {
      final value = live[r.date];
      if (value != null && value != r.liveStart) {
        await _db.dailyRecordDao.edit(
          r.id,
          DailyRecordsCompanion(liveStart: Value(value)),
        );
      }
    }
  }

  /// P1 indicators from arrival to [through], for their live counts and ages.
  /// [extra] are days not stored yet.
  List<DayIndicators> _ledger(
    Cohort c,
    List<DailyRecord> records,
    DateTime through,
    IndicatorParams params, {
    Map<DateTime, DayValues> extra = const {},
  }) => computeIndicators(
    cohort: (
      arrivalDate: c.arrivalDate,
      ageAtArrivalWk: c.ageAtArrivalWk,
      startCount: c.startCount,
      closedDate: null,
    ),
    records: [
      for (final r in records) dayInput(r),
      for (final MapEntry(key: date, value: v) in extra.entries)
        (
          date: date,
          eggsWhole: v.eggsWhole,
          eggsCracked: v.eggsCracked,
          feedKg: v.feedKg,
          deaths: v.deaths,
          culls: v.culls,
          added: v.added,
        ),
    ],
    through: through,
    params: params,
  );

  Future<Cohort> _openCohort(String id, DateTime date) async {
    final c = await cohort(id);
    if (c.closedAt != null) throw StateError('cohort $id is closed');
    _checkDate(c, date);
    return c;
  }

  bool _inLife(Cohort c, DateTime date) =>
      !date.isBefore(c.arrivalDate) && !date.isAfter(lastDay(c));

  void _checkDate(Cohort c, DateTime date) {
    if (!_inLife(c, date)) {
      throw ArgumentError.value(date, 'date', "outside the cohort's life");
    }
  }
}
