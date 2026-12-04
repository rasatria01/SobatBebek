// D-07 reminders, data side: reads the records, raises what is due and
// remembers it as an audit_log entry whose ref_id is the date.
import 'dart:convert';

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../data/converters.dart';
import '../data/database.dart';
import '../data/decision_service.dart';
import '../data/params/param_content.dart';
import '../data/params/param_store.dart';
import '../data/record_store.dart';
import '../domain/record_types.dart';
import 'reminder_rules.dart';

const eveningReminderKind = 'evening_reminder';
const backupReminderKind = 'backup_reminder';
const outcomeReminderKind = 'outcome_reminder';

/// A backup was exported; its time is the entry's ts.
const backupExportKind = 'backup_export';

/// A backup was restored; ref_id is when that backup was made.
const backupRestoreKind = 'backup_restore';

/// Whether the backup reminder is sent at all.
const backupReminderOn = true;

/// What a reminder notification says is made from this.
sealed class Reminder {
  const Reminder();
}

/// These cohorts have no record for today.
final class EveningReminder extends Reminder {
  const EveningReminder(this.cohortNames);

  final List<String> cohortNames;
}

final class BackupReminder extends Reminder {
  const BackupReminder();
}

/// A check of a plan being tried is due and lacks records (O-05).
final class OutcomeReminder extends Reminder {
  const OutcomeReminder();
}

/// Call after a backup was exported (T1-13); the next reminder counts from here.
Future<void> recordBackup(AppDatabase db, String farmId) => AuditLogWriter(db)
    .append(farmId: farmId, kind: backupExportKind, payload: backupExportKind);

/// Call on the data a restore brings in (T1-13): it is as backed up as the file
/// it came from, made at [madeAt], so the next reminder counts from there.
Future<void> recordRestore(AppDatabase db, String farmId, DateTime madeAt) {
  final now = db.clock.nowUtc();
  // A time ahead of the clock would silence the reminder.
  final made = (madeAt.isAfter(now) ? now : madeAt).toUtc().toIso8601String();
  return AuditLogWriter(
    db,
  ).append(farmId: farmId, kind: backupRestoreKind, refId: made, payload: made);
}

Future<(ReminderParams, String)> _params(AppDatabase db, String farmId) async {
  final store = ParamStore(db, farmId: farmId);
  final active = await store.active(ParamKind.reminders);
  if (active == null) throw StateError('no active reminders params');
  return (
    (active.content as RemindersContent).reminders,
    'reminders:${active.row.version}',
  );
}

/// The farm's reminder time in minutes after midnight, or the shipped default.
Future<int> reminderMinute(AppDatabase db, String farmId) async =>
    (await db.farmDao.current())?.reminderMinute ??
    (await _params(db, farmId)).$1.eveningMinute;

/// Raises the reminders that are due. [notify] is false if the notification
/// could not be shown; it is then tried again on the next run.
Future<void> sendReminders(
  AppDatabase db, {
  required String farmId,
  required Future<bool> Function(Reminder) notify,
  bool backup = backupReminderOn,
}) async {
  const date = LocalDateConverter();
  final (params, version) = await _params(db, farmId);
  final now = db.clock.nowUtc();
  final today = jakartaDate(now);

  /// The latest date [kind] was reminded.
  Future<DateTime?> last(String kind) async {
    final dates = [
      for (final e in await db.auditLogDao.ofKind(kind)) date.fromSql(e.refId!),
    ]..sort();
    return dates.lastOrNull;
  }

  Future<void> send(String kind, Reminder reminder, Object? details) async {
    if (!await notify(reminder)) return;
    await AuditLogWriter(db).appendOnce(
      farmId: farmId,
      kind: kind,
      refId: date.toSql(today),
      paramVersion: version,
      payload: jsonEncode({'date': date.toSql(today), 'cohorts': details}),
    );
  }

  final lacking = <Cohort>[];
  for (final c in await db.cohortDao.active()) {
    if (c.arrivalDate.isAfter(today)) continue;
    if (!hasDayData(await db.dailyRecordDao.forDay(c.id, today))) {
      lacking.add(c);
    }
  }
  final minute = await reminderMinute(db, farmId);
  if (eveningReminderDue(
    now: now,
    minute: minute,
    anyLacking: lacking.isNotEmpty,
    lastReminded: await last(eveningReminderKind),
  )) {
    await send(
      eveningReminderKind,
      EveningReminder([for (final c in lacking) c.name]),
      [for (final c in lacking) c.id],
    );
  }

  // Once a day from the reminder time, like the evening reminder.
  if (eveningReminderDue(
    now: now,
    minute: minute,
    anyLacking: await DecisionService(db, farmId: farmId).awaitsRecords(),
    lastReminded: await last(outcomeReminderKind),
  )) {
    await send(outcomeReminderKind, const OutcomeReminder(), null);
  }

  // Read before the checks below, so a restore's dry run reads every entry.
  final backups = [
    for (final e in await db.auditLogDao.ofKind(backupExportKind)) e.ts,
    for (final e in await db.auditLogDao.ofKind(backupRestoreKind))
      DateTime.parse(e.refId!),
  ]..sort();
  final lastBackupReminder = await last(backupReminderKind);
  // Nothing to back up before the first cohort.
  if (!backup || (await db.cohortDao.all()).isEmpty) return;
  final since = backups.lastOrNull ?? (await db.farmDao.current())!.createdAt;
  if (backupReminderDue(
    now: now,
    minute: minute,
    since: jakartaDate(since),
    lastReminded: lastBackupReminder,
    afterDays: params.backupAfterDays,
  )) {
    await send(backupReminderKind, const BackupReminder(), null);
  }
}
