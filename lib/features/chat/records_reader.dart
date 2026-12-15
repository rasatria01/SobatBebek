// O-02 (D-4): reads the records packet of one batch, the only records a
// question carries. Both the request and the sheet that shows what is sent are
// made from it.
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../core/clock.dart';
import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../data/record_store.dart';
import '../../domain/orchestrator/facts_packet.dart' show leadingCause;
import '../../domain/orchestrator/planner.dart' show shownCohortName;
import '../../domain/orchestrator/records_packet.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_text.dart';

/// The days sent, today included.
const packetDays = 14;

/// The result of the app's check as sent; none for a case that is not judged or
/// sends to the vet.
CheckResult? checkResultOf(AppLocalizations l10n, CaseView view) {
  final a = view.assessment;
  if (a == null || a.referral.referred) return null;
  return (
    cause: causeText(l10n, leadingCause(a)),
    confidence: switch (a.confidence) {
      null => null,
      final c => confidenceText(l10n, c),
    },
    steps: [for (final x in view.actions) (title: x.title, plan: x.plan)],
  );
}

/// The records of [cohortId] up to today. A day without a record is there with
/// blank values. The farm name is taken out of every text.
Future<RecordsPacket> readRecords(
  AppDatabase db, {
  required String farmId,
  required String cohortId,
  required AppLocalizations l10n,
  required Blocklist blocklist,
  CaseView? view,
}) async {
  // The app's widgets load the month names; a service on its own does not.
  await initializeDateFormatting('id');
  return db.transaction(() async {
    final summary = (await RecordStore(
      db,
      farmId: farmId,
    ).summaries()).firstWhere((s) => s.cohort.id == cohortId);
    final today = db.clock.today();
    final dates = [
      for (var i = packetDays - 1; i >= 0; i--)
        today.subtract(Duration(days: i)),
    ];
    final records = {
      for (final r in await db.dailyRecordDao.forCohort(cohortId, to: today))
        r.date: r,
    };
    final indicators = [
      for (final i in await db.indicatorDao.forCohort(cohortId, to: today))
        if (!i.date.isBefore(dates.first)) i,
    ];
    final byDate = {for (final i in indicators) i.date: i};
    final latest = indicators.where((i) => i.hdp7 != null).lastOrNull;
    final dayText = DateFormat('d MMM', 'id');
    final oneDecimal = NumberFormat('#,##0.0', 'id');
    final change = switch (latest?.dHdp7) {
      null => null,
      final v => (v * 10).round() / 10,
    };
    final farm = await db.farmDao.current();
    return RecordsPacket(
      batch:
          shownCohortName(summary.cohort.name, blocklist) ??
          l10n.caseCohortFallback,
      ageWeeks: summary.ageWk,
      liveBirds: summary.live,
      hdp7: latest?.hdp7,
      change: change == null
          ? null
          : change == 0
          ? l10n.answerChangeNone
          : (change < 0 ? l10n.answerChangeDown : l10n.answerChangeUp)(
              oneDecimal.format(change.abs()),
            ),
      days: [
        for (final date in dates)
          (
            date: dayText.format(date),
            layPct: byDate[date]?.hdp,
            eggs: switch ((
              records[date]?.eggsWhole,
              records[date]?.eggsCracked,
            )) {
              (final whole?, final cracked?) => whole + cracked,
              _ => null,
            },
            feedKg: records[date]?.feedKg,
            deaths: records[date]?.deaths,
          ),
      ],
      check: view == null ? null : checkResultOf(l10n, view),
    ).without(farm?.name ?? '', l10n.chatFarmHidden);
  });
}
