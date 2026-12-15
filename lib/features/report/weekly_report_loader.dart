// O-03 weekly report (T4-03): reads the farm's records and what the status
// cards already say, and hands them to the pure report in lib/domain/report.
// Nothing is worked out here and nothing is written.
import 'dart:convert';

import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/record_store.dart';
import '../../domain/orchestrator/case_pipeline.dart' show assessmentFromJson;
import '../../domain/orchestrator/status_advice.dart';
import '../../domain/record_types.dart';
import '../../domain/report/weekly_report.dart';
import '../cage/providers.dart' show VetFlags;
import '../case/providers.dart' show Unjudged, sendsToVet, vetFirst;

typedef LoadedReport = ({
  String farmId,
  WeeklyReport report,
  String farmName,
  DateTime today,

  /// The day the oldest cohort arrived; null while there is none.
  DateTime? firstDay,
});

/// The report of the 7 days ending on [to] (not after today). What is open
/// now, the vet flag and the advice of the status card, is read only for a week
/// that ends today: of an older week they would say what is true now.
Future<LoadedReport> loadWeeklyReport(
  AppDatabase db, {
  required DateTime to,
  required List<CaseRecord> cases,
  required VetFlags flags,
  required Unjudged unjudged,
}) => db.transaction(() async {
  final farm = (await db.farmDao.current())!;
  final store = RecordStore(db, farmId: farm.id);
  final today = store.today;
  final current = !to.isBefore(today);
  final cageNames = {for (final c in await db.cageDao.all()) c.id: c.name};
  final placements = await db.placementDao.all();
  final cohorts = await db.cohortDao.all();

  final inputs = <ReportCohort>[];
  for (final c in cohorts) {
    final records = await db.dailyRecordDao.forCohort(c.id);
    final closed = c.closedAt;
    // The latest row up to the day, as the status card reads it.
    final status = (await db.indicatorDao.forCohort(
      c.id,
      to: to,
    )).lastOrNull?.status;
    final leading = current
        ? vetFirst([
            for (final x in cases)
              if (x.cohortId == c.id) x,
          ], unjudged).firstOrNull
        : null;
    final usable =
        leading != null &&
        leading.status != CaseStatus.closed &&
        !sendsToVet(leading, unjudged) &&
        leading.posteriorJson != null;
    // Flags that cannot be read hold every open kelompok (fail safe).
    final vetOpen = current && flags.covers(c.id) && closed == null;
    inputs.add(
      ReportCohort(
        name: c.name,
        cohort: (
          arrivalDate: c.arrivalDate,
          ageAtArrivalWk: c.ageAtArrivalWk,
          startCount: c.startCount,
          closedDate: closed == null ? null : jakartaDate(closed),
        ),
        records: [for (final r in records) dayInput(r)],
        notes: {for (final r in records) r.date: ?r.note},
        cages: current
            ? [
                for (final p in placements)
                  if (p.cohortId == c.id && cageNames[p.cageId] != null)
                    cageNames[p.cageId]!,
              ]
            : const [],
        status: status,
        // Never "nothing to try" beside a vet case.
        advice: vetOpen
            ? null
            : statusAdvice(
                status: status,
                leading: status == CohortStatus.turun && usable
                    ? assessmentFromJson(jsonDecode(leading.posteriorJson!))
                    : null,
              ),
        vetOpen: vetOpen,
      ),
    );
  }
  final arrivals = [for (final c in cohorts) c.arrivalDate]..sort();
  return (
    farmId: farm.id,
    report: weeklyReport(
      cohorts: inputs,
      to: to,
      params: (await store.thresholds()).indicators,
    ),
    farmName: farm.name,
    today: today,
    firstDay: arrivals.firstOrNull,
  );
});
