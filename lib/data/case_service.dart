// R3 case service, data side: opens a case from a drop alert (O-01), runs
// K1, K3, R4 and R2 over it, takes the follow-up answer (K-02) and what the
// farmer reports, and reads cases back for the screens. Offline, no LLM.
//
// Sudden deaths open a case too, with or without a drop.
//
// A case stores its evidence when opened, and its inputs, result, parameter
// versions and engine version once assessed, with every such result kept in
// case_revision. Later changes are judged under the parameter versions it was
// first assessed with. Results are read as stored. A referral is never taken
// back.
//
// A case that cannot be assessed (parameters missing or invalid) stays open and
// is tried again on every run. That is "not judged", never "all clear".
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../core/ids.dart';
import '../core/logger.dart';
import '../domain/curve/status.dart';
import '../domain/evidence/evidence.dart';
import '../domain/evidence/extraction.dart';
import '../domain/indicators/indicators.dart';
import '../domain/orchestrator/case_pipeline.dart';
import '../domain/orchestrator/daily_pipeline.dart';
import '../domain/orchestrator/planner.dart';
import '../domain/photo/photo_signs.dart';
import '../domain/reasoning/bn.dart';
import '../domain/reasoning/catalog.dart';
import '../domain/reasoning/red_flags.dart';
import '../domain/reasoning/referral.dart';
import '../domain/reasoning/utility.dart';
import '../domain/reasoning/voi.dart';
import '../domain/record_types.dart';
import '../domain/safety/blocklist.dart';
import 'backup/backup.dart' show deleteQuietly, mediaDirectory, mediaFolder;
import 'converters.dart';
import 'database.dart';
import 'params/param_content.dart';
import 'params/param_store.dart';
import 'record_store.dart';

/// A case was opened; ref_id is the case.
const caseOpenKind = 'case_open';

/// Advice or a referral was given or changed; ref_id is the case and the hash
/// covers its evidence, inputs, posterior and recommendations.
const caseAdviceKind = 'case_advice';

/// A referral warning was given to the phone; ref_id is the case, with
/// "/same_day" for one that also asks for the same-day contact.
const referralNoticeKind = 'referral_notice';

/// Reported signs or an answer could not be taken in, so the farmer is sent to
/// a vet; ref_id is the case.
const caseUnjudgedKind = 'case_unjudged';

/// A referral summary (O-04) left through the share sheet, or may have; ref_id
/// is the case and the hash covers the summary's text.
const referralShareKind = 'referral_share';

/// R4 (O-02): the chat sent the farmer to the vet, or gave such a reply its
/// cohort; ref_id is the case, if there is one.
const chatReferralKind = 'chat_referral';

/// R4 (O-02): the farmer saved the signs screen, which lets advice through
/// again; ref_id is the case.
const chatHoldReleasedKind = 'chat_hold_released';

/// R4 (O-02): red flags the farmer has yet to deal with on the signs screen.
/// Until then no advice is shown for [cohortId], or for any cohort while it is
/// null.
typedef Hold = ({
  String id,
  String? cohortId,
  String? caseId,
  Set<RedFlag> flags,
  DateTime at, // when it was made, UTC
  /// A sudden death, which no box of the signs screen answers: the cohort
  /// has no death count, 0 included, dated on or after the hold and saved
  /// after it was made.
  bool awaitsDeaths,
});

/// Whether [hold] holds advice for the cohort. With null, whether it holds
/// every cohort.
bool holdCovers(Hold hold, String? cohortId) =>
    hold.cohortId == null || hold.cohortId == cohortId;

/// The flags of a stored hold; throws FormatException if they do not read back.
Set<RedFlag> heldFlags(String text) {
  final json = jsonDecode(text);
  if (json is List && json.isNotEmpty) {
    return {
      for (final code in json)
        RedFlag.values.firstWhere(
          (f) => f.code == code,
          orElse: () => throw const FormatException('message: bad flag'),
        ),
    };
  }
  throw const FormatException('message: bad flags');
}

/// A case could not be judged: parameters are missing or do not load, it cannot
/// be ranked, or newer code would drop a referral it has. The screen must then
/// send the farmer to a vet or Puskeswan, never show nothing. [cause] is for
/// the log.
class CaseNotJudged implements Exception {
  const CaseNotJudged(this.cause);

  final Object cause;

  @override
  String toString() => 'CaseNotJudged: $cause';
}

/// A drop that needs a case, as the daily run found it.
typedef NewCase = ({
  String cohortId,
  DateTime date,
  EvidenceSet evidence,
  List<DayIndicators> days,
  List<DayStatus> statuses,
  DateTime notBefore,
  int maxGapDays,
  String paramVersion, // of the evidence
});

/// One offered action with its test plan, filled in.
typedef CaseAction = ({
  int rank,
  ActionId action,
  String title,
  String plan,
  PlanValues values,
  double? eu,
  Confidence? confidence,
});

/// What the farmer said of a cohort before (O-02).
typedef Said = ({
  Set<Symptom> symptoms,
  List<SeenSign> visual,
  bool? suddenChange,
  List<FollowUp> answers,
});

typedef CaseView = ({
  CaseRecord row,
  Map<EvidenceId, Evidence> evidence, // as it was when the case opened
  /// Null while the case could not be judged. Its referral.unchecked lists the
  /// rules that could not be ruled out.
  CaseAssessment? assessment,
  List<CaseAction> actions, // by rank; not a ranking if assessment.notRanked
  /// The days the feed change question asks about; null if unassessed.
  int? feedChangeDays,
});

typedef _Params = ({
  BnContent bn,
  ActionCatalog catalog,
  UtilityParams? utility,
  PlanParams plan,
  ShippedValues? shipped, // behind versions edited on the phone (K-03)
  String version,
});

/// "bn:2,actions:1" by kind.
Map<ParamKind, int> paramVersions(String text) => {
  for (final part in text.split(','))
    if (part.split(':') case [final code, final number])
      ParamKind.values.firstWhere((k) => k.code == code): int.parse(number),
};

/// Whether stored signs report a red flag (R4). Signs that cannot be read count
/// as reported.
bool redFlagReported(String? signsText) {
  if (signsText == null) return false;
  try {
    final s = signsFromJson(jsonDecode(signsText));
    return [
      s.nerve,
      s.bleeding,
      s.breathing,
      s.asksForTreatment,
    ].contains(true);
  } on FormatException {
    return true;
  }
}

const _date = LocalDateConverter();
const _day = Duration(days: 1);

bool _withReferral(ActionId a) => a == ActionId.a4 || a == ActionId.a6;

/// The higher of two death counts; null only if neither is known.
int? _higher(int? a, int? b) => a == null || (b != null && b > a) ? b : a;

class CaseService {
  CaseService(
    this._db, {
    required this.farmId,
    this.blocklist,
    this.engineVersion = caseEngineVersion,
    Logger? log,
  }) : _log = log ?? Logger();

  /// [caseEngineVersion]; a test passes a later one.
  final int engineVersion;

  final AppDatabase _db;
  final String farmId;

  /// Needed for the action catalog.
  final Blocklist? blocklist;
  final Logger _log;

  /// Holds that could not be saved, kept while the app runs.
  final _unsaved = <Hold>[];

  late final _store = ParamStore(_db, farmId: farmId, blocklist: blocklist);
  late final _records = RecordStore(_db, farmId: farmId);

  /// Opens the case of a drop, with its evidence; null if the drop has one.
  Future<String?> openFromAlert(NewCase found) => _db.transaction(() async {
    // Asked again under the write lock: the app and the job (D-07) both run.
    final cased = {
      for (final c in await _db.caseDao.all())
        if (c.cohortId == found.cohortId && c.trigger != CaseTrigger.question)
          ?c.alertDate,
    };
    final due = dueAlert(
      days: found.days,
      statuses: found.statuses,
      alerted: cased,
      notBefore: found.notBefore,
      maxGapDays: found.maxGapDays,
    );
    return due == null
        ? null
        : _open(found.cohortId, found.date, found.evidence, found.paramVersion);
  });

  /// The case a question about a cohort is answered from (O-02): its newest
  /// one still within its test plan. Null if there is none, or if the message
  /// brings [symptoms], photo signs ([visual], E8) or an answer about a sudden
  /// feed change that it does not hold: a new case is then opened. Throws [CaseNotJudged] if the plan cannot
  /// be loaded.
  Future<String?> caseForQuestion(
    String cohortId, {
    Set<Symptom> symptoms = const {},
    bool? saysSuddenChange,
    List<SeenSign> visual = const [],
  }) async {
    final horizon = (await _activeParams()).plan.checkDayLast;
    final today = _db.clock.today();
    for (final row in await cases(cohortId: cohortId)) {
      if (row.status == CaseStatus.closed ||
          today.difference(_dateOf(row)).inDays > horizon) {
        continue;
      }
      final a = _stored(row);
      // Not judged: it stays the one, and sends to the vet.
      if (a == null) return row.id;
      final adds =
          symptoms.isNotEmpty && a.observed[EvidenceId.e7] != true ||
          visual.isNotEmpty && a.observed[EvidenceId.e8] != true ||
          switch (saysSuddenChange) {
            null => false,
            true => a.observed[EvidenceId.e9] != true,
            false => a.observed[EvidenceId.e9] == null,
          };
      return adds ? null : row.id;
    }
    return null;
  }

  /// Opens the case of a question (O-02), still to be assessed. [date] is the
  /// day of the data it reads; null leaves it to the day it is opened. It takes
  /// that day from no alert.
  Future<String> openFromQuestion({
    required String cohortId,
    required DateTime? date,
    required EvidenceSet evidence,
    required String paramVersion,
  }) => _db.transaction(
    () => _open(cohortId, date, evidence, paramVersion, CaseTrigger.question),
  );

  /// What the farmer already said or answered in the newest case of the cohort,
  /// if it is recent enough, so that the case of a new question (O-02) does not
  /// forget it or ask it again.
  Future<Said> said(String cohortId) async =>
      _said(cohortId, (await _activeParams()).plan.checkDayLast);

  /// As [said]; with [before], of the newest case older than that one.
  Future<Said> _said(String cohortId, int horizon, [String? before]) async {
    final today = _db.clock.today();
    final row = (await cases(cohortId: cohortId))
        .where((c) => before == null || c.id.compareTo(before) < 0)
        .firstOrNull;
    if (row == null || today.difference(_dateOf(row)).inDays > horizon) {
      return (
        symptoms: const <Symptom>{},
        visual: const <SeenSign>[],
        suddenChange: null,
        answers: const <FollowUp>[],
      );
    }
    final evidence = evidenceFromJson(jsonDecode(row.evidenceJson));
    final codes = evidence[EvidenceId.e7]?.inputs['symptoms'];
    final seen = evidence[EvidenceId.e8]?.inputs['signs'];
    final sudden = evidence[EvidenceId.e9]?.inputs['farmer_says_sudden'];
    final inputs = row.inputsJson;
    return (
      symptoms: {
        if (codes is List)
          for (final s in Symptom.values)
            if (codes.contains(s.code)) s,
      },
      visual: [
        if (seen is List)
          for (final s in seen)
            if (s case {'code': final String code, 'confidence': final num c})
              (code: code, confidence: c.toDouble()),
      ],
      suddenChange: sudden is bool ? sudden : null,
      answers: inputs == null
          ? const <FollowUp>[]
          : CaseInputs.fromJson(jsonDecode(inputs)).answers,
    );
  }

  /// Keeps the reply of the chat that sends to the vet (R4), and audits it.
  /// With [flags] it also holds advice back until the signs screen is saved: it
  /// then never fails, and a hold that cannot be saved is kept while the app
  /// runs. Returns its id.
  Future<String> addVetReply({
    String? cohortId,
    String? caseId,
    Set<RedFlag> flags = const {},
    required String paramVersion,
  }) async {
    final codes = [for (final f in flags) f.code];
    try {
      return await _db.transaction(() async {
        final id = await _db.messageDao.add(
          MessagesCompanion(
            farmId: Value(farmId),
            caseId: Value(caseId),
            cohortId: Value(cohortId),
            role: const Value(MessageRole.vet),
            heldSigns: Value(codes.isEmpty ? null : jsonEncode(codes)),
          ),
        );
        await AuditLogWriter(_db).append(
          farmId: farmId,
          kind: chatReferralKind,
          refId: caseId,
          paramVersion: paramVersion,
          payload: jsonEncode({'cohort_id': cohortId, 'flags': codes}),
        );
        return id;
      });
    } catch (error) {
      if (flags.isEmpty) rethrow;
      // The type only: the message of a database fault can quote the row.
      _log.error('hold not saved: ${error.runtimeType}');
      final id = _db.ids.next();
      _unsaved.add((
        id: id,
        cohortId: cohortId,
        caseId: caseId,
        flags: flags,
        at: _db.clock.nowUtc(),
        awaitsDeaths: false, // worked out when read
      ));
      return id;
    }
  }

  /// The holds still in force (R4), oldest first.
  Future<List<Hold>> holds() async {
    final kept = <Hold>[
      for (final m in await _db.messageDao.all())
        if (m.role == MessageRole.vet && m.releasedAt == null)
          if (m.heldSigns case final signs?)
            (
              id: m.id,
              cohortId: m.cohortId,
              caseId: m.caseId,
              flags: heldFlags(signs),
              at: m.createdAt,
              awaitsDeaths: false,
            ),
      ..._unsaved,
    ];
    return [
      for (final h in kept)
        (
          id: h.id,
          cohortId: h.cohortId,
          caseId: h.caseId,
          flags: h.flags,
          at: h.at,
          awaitsDeaths: await _awaitsDeaths(h),
        ),
    ];
  }

  Future<bool> _awaitsDeaths(Hold hold) async {
    if (!hold.flags.contains(RedFlag.suddenDeath)) return false;
    final cohortId = hold.cohortId;
    if (cohortId == null) return true;
    final since = jakartaDate(hold.at);
    return !(await _db.dailyRecordDao.forCohort(cohortId)).any(
      (r) =>
          r.deaths != null &&
          !r.date.isBefore(since) &&
          r.updatedAt.isAfter(hold.at),
    );
  }

  /// Whether advice is held back for the cohort; with null, for every cohort.
  Future<bool> held(String? cohortId) async =>
      (await holds()).any((h) => holdCovers(h, cohortId));

  /// Gives a hold its cohort, and the case on which its signs can be saved. One
  /// that has another cohort keeps it.
  Future<void> attachHold(
    String id, {
    required String cohortId,
    String? caseId,
  }) async {
    final i = _unsaved.indexWhere((h) => h.id == id);
    if (i >= 0) {
      final old = _unsaved[i];
      if (old.cohortId == null || old.cohortId == cohortId) {
        _unsaved[i] = (
          id: id,
          cohortId: cohortId,
          caseId: caseId ?? old.caseId,
          flags: old.flags,
          at: old.at,
          awaitsDeaths: false,
        );
      }
      return;
    }
    await _db.transaction(() async {
      final row = await _db.messageDao.byId(id);
      if (row == null ||
          row.heldSigns == null ||
          row.releasedAt != null ||
          row.cohortId != null && row.cohortId != cohortId) {
        return;
      }
      final target = caseId ?? row.caseId;
      if (row.cohortId == cohortId && row.caseId == target) return;
      await _db.messageDao.edit(
        id,
        MessagesCompanion(cohortId: Value(cohortId), caseId: Value(target)),
      );
      await AuditLogWriter(_db).append(
        farmId: farmId,
        kind: chatReferralKind,
        refId: target,
        paramVersion: 'hold',
        payload: jsonEncode({'hold': id, 'cohort_id': cohortId}),
      );
    });
  }

  /// The farmer saved the signs screen of a case: the holds of its cohort that
  /// the screen showed have been dealt with, but for one still awaiting a death
  /// count. One that has no cohort yet stays. Returns those that ended.
  Future<Set<String>> _release(
    CaseRecord row,
    ReportedSigns signs,
    Set<String> shown,
  ) async {
    final ended = <String>{};
    for (final h in await holds()) {
      if (h.cohortId != row.cohortId ||
          !shown.contains(h.id) ||
          h.awaitsDeaths) {
        continue;
      }
      ended.add(h.id);
      if (_unsaved.any((u) => u.id == h.id)) continue;
      await _db.messageDao.edit(
        h.id,
        MessagesCompanion(releasedAt: Value(_db.clock.nowUtc())),
      );
      await AuditLogWriter(_db).append(
        farmId: farmId,
        kind: chatHoldReleasedKind,
        refId: row.id,
        paramVersion: row.paramVersion,
        payload: jsonEncode({'hold': h.id, 'signs': signsJson(signs)}),
      );
    }
    return ended;
  }

  /// The days with sudden deaths (R4) that no case reads yet, at most one per
  /// cohort: the latest, among those recent enough for one case to read them
  /// all. Throws [CaseNotJudged] if the limit cannot be loaded.
  Future<List<({String cohortId, DateTime date})>> uncoveredDeaths() async {
    final params = await _activeParams();
    final limit = params.catalog.referral.suddenDeathsAtLeast;
    final window = params.plan.deathsWindowDays;
    final today = _db.clock.today();
    final since = today.subtract(Duration(days: window - 1));
    final found = <({String cohortId, DateTime date})>[];
    for (final cohort in await _db.cohortDao.all()) {
      DateTime? latest;
      for (final r in await _db.dailyRecordDao.forCohort(cohort.id)) {
        if ((r.deaths ?? 0) >= limit &&
            !r.date.isBefore(since) &&
            !r.date.isAfter(today) &&
            !await _covered(cohort.id, r.date, window)) {
          latest = r.date;
        }
      }
      if (latest != null) found.add((cohortId: cohort.id, date: latest));
    }
    return found;
  }

  /// Opens the case of a day of sudden deaths; null if a case reads that day.
  Future<String?> openFromDeaths({
    required String cohortId,
    required DateTime date,
    required EvidenceSet evidence,
    required String paramVersion,
  }) async {
    // Loaded before the write lock is taken.
    final window = (await _activeParams()).plan.deathsWindowDays;
    return _db.transaction(
      () async => await _covered(cohortId, date, window)
          ? null
          : _open(cohortId, date, evidence, paramVersion),
    );
  }

  /// Whether a case of the cohort reads the deaths of [date]; [window] stands in
  /// for one not judged yet.
  Future<bool> _covered(String cohortId, DateTime date, int window) async {
    for (final c in await _db.caseDao.all()) {
      if (c.cohortId != cohortId || c.status == CaseStatus.closed) continue;
      final inputs = c.inputsJson;
      if (inputs == null) {
        if (date.difference(_dateOf(c)).inDays.abs() < window) return true;
        continue;
      }
      final read = CaseInputs.fromJson(jsonDecode(inputs));
      final i = date.difference(read.deathsFrom).inDays;
      if (i >= 0 && i < read.dailyDeaths.length) return true;
    }
    return false;
  }

  Future<String> _open(
    String cohortId,
    DateTime? date,
    EvidenceSet found,
    String paramVersion, [
    CaseTrigger trigger = CaseTrigger.alert,
  ]) async {
    final evidence = evidenceJson(found);
    final id = await _db.caseDao.add(
      CasesCompanion(
        farmId: Value(farmId),
        cohortId: Value(cohortId),
        openedAt: Value(_db.clock.nowUtc()),
        trigger: Value(trigger),
        alertDate: Value(date),
        status: const Value(CaseStatus.open),
        evidenceJson: Value(jsonEncode(evidence)),
        paramVersion: Value(paramVersion),
      ),
    );
    await AuditLogWriter(_db).append(
      farmId: farmId,
      kind: caseOpenKind,
      refId: id,
      paramVersion: paramVersion,
      payload: jsonEncode({
        'cohort_id': cohortId,
        'date': date == null ? null : _date.toSql(date),
        'evidence': evidence,
      }),
    );
    return id;
  }

  /// Assesses the cases still waiting for it, and checks the others against the
  /// records: new deaths can refer a case whenever they are saved, and prices
  /// set while the case is recent can rank it. A failure of one case is
  /// logged and does not stop the others.
  Future<void> advance() async {
    final cache = <String, _Params>{};
    // A closed case is looked at too: late records can still refer it.
    for (final c in await _db.caseDao.all()) {
      try {
        // Both read before the write lock, which the other process may be
        // waiting for: a case with nothing new never takes it, and parameters,
        // which never change under a version, are loaded outside it.
        final judged = c.posteriorJson != null;
        if (judged &&
            jsonEncode((await _refreshed(c)).inputs.toJson()) == c.inputsJson) {
          continue;
        }
        cache[judged ? c.paramVersion : ''] ??= judged
            ? await _storedParams(c)
            : await _activeParams();
        await _evaluate(c.id, automatic: true, cache: cache);
      } catch (error, stack) {
        _log.error('case not assessed', error, stack);
      }
    }
  }

  /// Red-flag signs, or a request for treatment, from a pick list (and from
  /// extraction later). They are saved first, then go through the referral
  /// gate; saving them also ends the holds of the cohort that the screen showed
  /// ([shown], O-02), with nothing reported too. Throws [CaseNotJudged] if the case cannot be judged now; the signs
  /// stay and are judged by a later run. Any other error means they were not
  /// saved.
  Future<void> reportSigns(
    String caseId,
    ReportedSigns signs, {
    Set<String> shown = const {},
  }) async {
    try {
      final ended = await _db.transaction(() async {
        final row = await _row(caseId);
        await _db.caseDao.edit(
          caseId,
          CasesCompanion(
            // A case closed after its checks (O-05) opens again: a red flag is
            // never turned away.
            status: row.status == CaseStatus.closed
                ? Value(_stored(row)!.status)
                : const Value.absent(),
            signsJson: Value(
              jsonEncode(signsJson(mergeSigns(_signs(row), signs))),
            ),
          ),
        );
        return _release(row, signs, shown);
      });
      _unsaved.removeWhere((h) => ended.contains(h.id));
    } catch (_) {
      await _logUnjudged(caseId, {'unsaved_signs': signsJson(signs)});
      rethrow;
    }
    try {
      await _evaluate(caseId);
    } catch (error, stack) {
      await _notJudged(caseId, error, stack);
    }
  }

  /// Logs that the farmer is sent to a vet and throws [CaseNotJudged].
  Future<Never> _notJudged(
    String caseId,
    Object error,
    StackTrace stack,
  ) async {
    _log.error('case not judged', error, stack);
    await _logUnjudged(caseId, const {});
    Error.throwWithStackTrace(
      error is CaseNotJudged ? error : CaseNotJudged(error),
      stack,
    );
  }

  /// A failure here must not keep the farmer from being sent to the vet.
  Future<void> _logUnjudged(String caseId, Map<String, Object?> what) async {
    try {
      final row = await _row(caseId);
      await AuditLogWriter(_db).appendOnce(
        farmId: farmId,
        kind: caseUnjudgedKind,
        refId: caseId,
        paramVersion: row.paramVersion,
        payload: jsonEncode({'signs': row.signsJson, ...what}),
      );
    } catch (error, stack) {
      _log.error('unjudged report not logged', error, stack);
    }
  }

  /// Answers the pending question from its pick list; the whole case, the
  /// referral gate included, is judged again. [question] is the one the farmer
  /// was shown: StateError if the case asks another by now, or none. Throws
  /// [CaseNotJudged] if the answer cannot be judged.
  // A count of cracked eggs (E3) is never asked: the day of an alert case has
  // an egg count, which needs the cracked ones. A case opened by a question
  // (O-02) on a day without one does not ask it either.
  Future<void> answer(
    String caseId,
    EvidenceId question,
    QuestionAnswer answer,
  ) async {
    var judging = false;
    try {
      await _db.transaction(() async {
        final row = await _row(caseId);
        if (row.status != CaseStatus.asked ||
            _stored(row)?.question != question) {
          throw StateError('case $caseId does not ask ${question.code}');
        }
        final choices = questionAnswers[question];
        if (choices == null || !choices.containsKey(answer)) {
          throw ArgumentError.value(answer, 'answer', 'not for this question');
        }
        judging = true;
        await _evaluate(
          caseId,
          answer: (
            evidence: question,
            answer: answer,
            abnormal: choices[answer],
          ),
        );
      });
    } catch (error, stack) {
      if (!judging) rethrow;
      // Outside the transaction, which has rolled back.
      await _notJudged(caseId, error, stack);
    }
  }

  /// Logs a shared referral summary of [text]. [pdf] is given once the phone
  /// reports it shared: it is then kept under the media folder, unless the
  /// referral's rules are no longer [ruleIds], which it was written from. A
  /// summary kept before is replaced only once the new one is recorded.
  Future<void> recordReferralShare(
    String caseId, {
    required String ruleIds,
    required String text,
    Uint8List? pdf,
  }) async {
    Future<ReferralRow> referral() async =>
        (await _db.referralDao.all()).firstWhere((r) => r.caseId == caseId);
    final before = await referral();
    // Written aside first. A restored row's id is not trusted as a file name.
    File? part;
    final media = pdf == null || before.ruleIds != ruleIds
        ? null
        : await mediaDirectory(_db);
    if (media != null && isUuid(before.id)) {
      final aside = File('${media.path}/referral/${before.id}.pdf.part');
      try {
        await aside.parent.create(recursive: true);
        await aside.writeAsBytes(pdf!, flush: true);
        part = aside;
      } on FileSystemException catch (error, stack) {
        _log.error('referral summary not kept', error, stack);
        if (await aside.exists()) await deleteQuietly(aside);
      }
    }
    try {
      var current = false;
      await _db.transaction(() async {
        final row = await _row(caseId);
        final now = await referral();
        current = pdf != null && now.ruleIds == ruleIds;
        if (current) {
          await _db.referralDao.edit(
            now.id,
            ReferralsCompanion(
              pdfPath: part == null
                  ? const Value.absent()
                  : Value('$mediaFolder/referral/${now.id}.pdf'),
              sharedAt: Value(_db.clock.nowUtc()),
            ),
          );
        }
        await AuditLogWriter(_db).append(
          farmId: farmId,
          kind: referralShareKind,
          refId: caseId,
          paramVersion: row.paramVersion,
          payload: text,
        );
      });
      if (current && part != null) {
        try {
          await part.rename(part.path.substring(0, part.path.length - 5));
        } on FileSystemException catch (error, stack) {
          _log.error('referral summary not kept', error, stack);
          await _db.referralDao.edit(
            before.id,
            ReferralsCompanion(pdfPath: Value(before.pdfPath)),
          );
        }
      }
    } finally {
      if (part != null && await part.exists()) await deleteQuietly(part);
    }
  }

  /// Live cases, newest first; of one cohort if [cohortId] is given.
  Future<List<CaseRecord>> cases({String? cohortId}) async => [
    for (final c in (await _db.caseDao.all()).reversed)
      if (cohortId == null || c.cohortId == cohortId) c,
  ];

  /// The result of a stored case, computed again from what it stored, under the
  /// parameter versions it names. Null if it was never assessed. Only a case of
  /// this [engineVersion] is certain to give what it stored.
  Future<CaseAssessment?> replay(String caseId) async {
    final row = await _row(caseId);
    if (row.posteriorJson == null) return null;
    return _assess(
      await _storedParams(row),
      evidenceFromJson(jsonDecode(row.evidenceJson)),
      CaseInputs.fromJson(jsonDecode(row.inputsJson!)),
    );
  }

  /// A case with its plans filled in. [cohortFallback] stands in for a cohort
  /// name the plan text may not carry.
  Future<CaseView> view(String caseId, {required String cohortFallback}) =>
      _db.transaction(() async {
        final row = await _row(caseId);
        final evidence = evidenceFromJson(jsonDecode(row.evidenceJson));
        final assessment = _stored(row);
        if (assessment == null) {
          return (
            row: row,
            evidence: evidence,
            assessment: null,
            actions: const <CaseAction>[],
            feedChangeDays: null,
          );
        }
        final params = await _storedParams(row);
        final catalog = params.catalog;
        final actions = <CaseAction>[];
        for (final r in await _recommendations(caseId)) {
          if (assessment.referral.referred && !_withReferral(r.actionId)) {
            continue;
          }
          final values = planValuesFromJson(jsonDecode(r.planJson));
          final text = fillPlan(
            catalog.actions.firstWhere((a) => a.id == r.actionId),
            values,
            blocklist: blocklist!,
            cohortFallback: cohortFallback,
          );
          actions.add((
            rank: r.rank,
            action: r.actionId,
            title: text.title,
            plan: text.plan,
            values: values,
            eu: r.eu,
            confidence: r.confidence,
          ));
        }
        return (
          row: row,
          evidence: evidence,
          assessment: assessment,
          actions: actions,
          feedChangeDays: params.bn.evidence.feedChangeWindowDays,
        );
      });

  /// For a restored database (T1-13), whose rows are not trusted: throws unless
  /// every case reads back consistently and its plans can be filled, with no
  /// stored text a screen may show being blocked. A case of this engine must
  /// also replay to exactly what is stored. A decision reason that may not be
  /// shown is cleared.
  Future<void> verify() async {
    Never bad(String what) => throw FormatException('case: bad stored $what');
    final cases = await _db.caseDao.all();
    final ids = {for (final c in cases) c.id};
    final recommendations = await _db.recommendationDao.all();
    final referrals = await _db.referralDao.all();
    final revisions = await _db.caseRevisionDao.all();
    if (recommendations.any((r) => !ids.contains(r.caseId))) {
      bad('recommendation');
    }
    if (referrals.any((r) => !ids.contains(r.caseId))) bad('referral');
    if (revisions.any((r) => !ids.contains(r.caseId))) bad('revision');
    // O-05: one decision a case, checks of a decision and finite numbers.
    final decisions = await _db.decisionDao.all();
    final outcomes = await _db.outcomeDao.all();
    if (decisions.any(
          (d) =>
              !ids.contains(d.caseId) ||
              d.choice == DecisionChoice.accept && d.actionId == null,
        ) ||
        {for (final d in decisions) d.caseId}.length != decisions.length) {
      bad('decision');
    }
    final decided = {for (final d in decisions) d.id};
    if (outcomes.any(
      (o) =>
          !decided.contains(o.decisionId) ||
          [
            o.hdp7Before,
            o.hdp7After,
            o.residualDelta,
          ].any((v) => v != null && !v.isFinite),
    )) {
      bad('outcome');
    }
    if ((await _db.learningCountDao.all()).any(
      (c) => !c.alpha.isFinite || !c.beta.isFinite,
    )) {
      bad('counts');
    }
    for (final d in await _db.select(_db.decisions).get()) {
      if (d.reason case final reason? when !reasonFits(reason, blocklist!)) {
        await (_db.update(_db.decisions)..where((t) => t.id.equals(d.id)))
            .write(const DecisionsCompanion(reason: Value(null)));
      }
    }
    void checkInputs(String text) {
      final name = CaseInputs.fromJson(jsonDecode(text)).cohortName;
      if (!cohortNameFits(name)) bad('cohort name');
    }

    for (final c in cases) {
      void scan(Object? value) {
        switch (value) {
          case final String text when blocklist!.isBlocked(text):
            bad('evidence');
          case final Map<String, dynamic> map:
            map.keys.forEach(scan);
            map.values.forEach(scan);
          case final List<dynamic> list:
            list.forEach(scan);
        }
      }

      scan(jsonDecode(c.evidenceJson));
      evidenceFromJson(jsonDecode(c.evidenceJson));
      _signs(c);
      final stored = await _recommendations(c.id);
      final referral = referrals.where((r) => r.caseId == c.id).firstOrNull;
      final history = revisions.where((r) => r.caseId == c.id).toList();
      if (c.posteriorJson == null) {
        if (c.inputsJson != null ||
            c.engineVersion != null ||
            stored.isNotEmpty ||
            referral != null ||
            history.isNotEmpty ||
            c.status != CaseStatus.open ||
            decisions.any((d) => d.caseId == c.id)) {
          bad('open case');
        }
        continue;
      }
      final engine = c.engineVersion;
      if (engine == null || engine < 1 || engine > engineVersion) bad('engine');
      checkInputs(c.inputsJson!);
      for (final r in history) {
        checkInputs(r.inputsJson);
        assessmentFromJson(jsonDecode(r.posteriorJson));
        paramVersions(r.paramVersion);
      }
      final latest = history.lastOrNull;
      if ((
            latest?.inputsJson,
            latest?.posteriorJson,
            latest?.paramVersion,
            latest?.engineVersion,
          ) !=
          (c.inputsJson, c.posteriorJson, c.paramVersion, engine)) {
        bad('history');
      }
      final a = _stored(c)!;
      // O-05: only a ranked recommendation takes a decision. A referral may
      // have come after it.
      if (decisions.any((d) => d.caseId == c.id)) {
        bool ranked(CaseAssessment r) =>
            r.status == CaseStatus.recommended && r.notRanked == null;
        if (!ranked(a) &&
            !(a.status == CaseStatus.referred &&
                history.any(
                  (r) =>
                      ranked(assessmentFromJson(jsonDecode(r.posteriorJson))),
                ))) {
          bad('decision');
        }
      }
      if (c.status == CaseStatus.closed) {
        // Only the last check of a decision (O-05) closes a case, never a
        // referred one.
        final lastDay = (await _storedParams(c)).plan.checkDayLast;
        final decision = decisions.where((d) => d.caseId == c.id).firstOrNull;
        if (a.status != CaseStatus.recommended ||
            !outcomes.any(
              (o) => o.decisionId == decision?.id && o.checkDay == lastDay,
            )) {
          bad('status');
        }
      } else if (c.status != a.status) {
        bad('status');
      }
      if (referral?.ruleIds !=
          (a.referral.referred
              ? jsonEncode(ruleCodes(a.referral.fired))
              : null)) {
        bad('referral');
      }
      for (final (i, r) in stored.indexed) {
        if (r.rank != i + 1 ||
            a.blocked.containsKey(r.actionId) ||
            (a.referral.referred &&
                (!_withReferral(r.actionId) || r.eu != null))) {
          bad('recommendation');
        }
      }
      if (engine == engineVersion) {
        final again = (await replay(c.id))!;
        if (jsonEncode(assessmentJson(again)) != c.posteriorJson) bad('result');
        final expected = _rows(
          again,
          CaseInputs.fromJson(jsonDecode(c.inputsJson!)),
          (await _storedParams(c)).plan,
        );
        if (stored.length != expected.length) bad('recommendation');
        for (final (i, r) in stored.indexed) {
          final e = expected[i];
          if ((r.rank, r.actionId, r.eu, r.confidence, r.planJson) !=
              (e.rank, e.action, e.eu, e.confidence, e.planJson)) {
            bad('recommendation');
          }
        }
      }
      await view(c.id, cohortFallback: '-');
    }
  }

  /// Judges a case, for the first time or again with what is new, and stores
  /// the result with its revision and audit entry. Throws [CaseNotJudged].
  ///
  /// An [automatic] run writes a first result, a changed referral, newly saved
  /// signs and, while the case is recent, a change in what could not be ruled
  /// out or ranked. A result of an older engine, and a closed case, it only
  /// replaces to add a referral rule.
  Future<void> _evaluate(
    String caseId, {
    FollowUp? answer,
    bool automatic = false,
    Map<String, _Params>? cache,
  }) => _db.transaction(() async {
    final row = await _row(caseId);
    final closed = row.status == CaseStatus.closed;
    if (closed && !automatic) throw StateError('case $caseId is closed');
    final before = _stored(row);
    if (closed && before == null) return;
    _Params? params;
    CaseInputs inputs;
    var late = false;
    var signsNew = false;
    if (before == null) {
      params = cache?[''] ?? await _activeParams();
      cache?[''] = params;
      inputs = (await _facts(row, params)).copyWith(
        signs: _signs(row),
        answers: row.trigger == CaseTrigger.question
            ? await _carried(row, params.plan.checkDayLast)
            : null,
      );
    } else {
      (:inputs, :late, :signsNew) = await _refreshed(row);
      if (automatic && jsonEncode(inputs.toJson()) == row.inputsJson) return;
      params = cache?[row.paramVersion] ?? await _storedParams(row);
      cache?[row.paramVersion] = params;
    }
    if (answer != null) {
      inputs = inputs.copyWith(answers: [...inputs.answers, answer]);
    }
    final result = _assess(
      params,
      evidenceFromJson(jsonDecode(row.evidenceJson)),
      inputs,
    );
    if (before != null) {
      final fired = before.referral.fired;
      if (!result.referral.fired.containsAll(fired)) {
        final error = CaseNotJudged('case $caseId would lose a referral rule');
        if (!automatic) throw error;
        _log.error('referral kept as stored', error);
        return;
      }
      if (automatic && result.referral.fired.length == fired.length) {
        if (closed) return;
        final changed =
            signsNew ||
            !late &&
                (result.notRanked != before.notRanked ||
                    !setEquals(
                      result.referral.unchecked,
                      before.referral.unchecked,
                    ));
        if (row.engineVersion != engineVersion || !changed) return;
      }
    }
    await _write(row, params, inputs, result);
  });

  /// The follow-up answers (K-02) an earlier case of the cohort has to signs
  /// the case of a question (O-02) does not observe itself.
  Future<List<FollowUp>> _carried(CaseRecord row, int horizon) async {
    final evidence = evidenceFromJson(jsonDecode(row.evidenceJson));
    return [
      for (final a in (await _said(row.cohortId, horizon, row.id)).answers)
        if (evidence[a.evidence]?.abnormal == null) a,
    ];
  }

  /// The inputs of a judged case with what the records add to them now. [late]:
  /// the days it watches are over.
  Future<({CaseInputs inputs, bool late, bool signsNew})> _refreshed(
    CaseRecord row,
  ) async {
    // What the case reads is known from what it stored: nothing is loaded.
    final old = CaseInputs.fromJson(jsonDecode(row.inputsJson!));
    final stored = _stored(row)!;
    final referred = stored.referral.referred;
    final days = old.dailyDeaths.length;
    final late = _db.clock.today().isAfter(
      old.deathsFrom.add(_day * (days - 1)),
    );
    var deaths = await _deaths(row.cohortId, old.deathsFrom, days);
    // A referred case keeps what was judged: a corrected record must not take
    // the referral back, but more deaths still count.
    if (referred) {
      deaths = [
        for (final (i, d) in deaths.indexed) _higher(old.dailyDeaths[i], d),
      ];
    }
    final signs = mergeSigns(old.signs, _signs(row));
    // Late, advice is no longer refreshed; the referral gate still is.
    final farm = !late && !referred ? await _db.farmDao.current() : null;
    // A price is only filled in, never replaced. A null here keeps what was.
    bool unset(int? price) => price == null || price == 0;
    final waitsForPrice =
        stored.notRanked == NotRanked.noEggPrice ||
        stored.notRanked == NotRanked.noFeedPrice;
    final egg = unset(old.eggPriceRp) ? farm?.eggPriceRp : null;
    final inputs = old.copyWith(
      dailyDeaths: deaths,
      signs: signs,
      eggPriceRp: egg,
      // Only for a case waiting for a price: a ranked one did not use it, and
      // without an egg price it would change nothing yet.
      feedPriceRp:
          waitsForPrice &&
              unset(old.feedPriceRp) &&
              !(unset(egg) && unset(old.eggPriceRp))
          ? farm?.feedPriceRp
          : null,
    );
    return (inputs: inputs, late: late, signsNew: signs != old.signs);
  }

  /// The stored result, read without judging anything again.
  CaseAssessment? _stored(CaseRecord row) => row.posteriorJson == null
      ? null
      : assessmentFromJson(jsonDecode(row.posteriorJson!));

  ReportedSigns _signs(CaseRecord row) => row.signsJson == null
      ? noSigns
      : signsFromJson(jsonDecode(row.signsJson!));

  CaseAssessment _assess(
    _Params params,
    Map<EvidenceId, Evidence> evidence,
    CaseInputs inputs,
  ) =>
      assessCase(
        bn: params.bn.network!,
        catalog: params.catalog,
        utility: params.utility,
        evidence: evidence,
        inputs: inputs,
        shipped: params.shipped,
      ) ??
      (throw const CaseNotJudged('no utility params to rank the case with'));

  Future<void> _write(
    CaseRecord row,
    _Params params,
    CaseInputs inputs,
    CaseAssessment result,
  ) async {
    final inputsText = jsonEncode(inputs.toJson());
    final posterior = jsonEncode(assessmentJson(result));
    await _db.caseDao.edit(
      row.id,
      CasesCompanion(
        status: Value(result.status),
        inputsJson: Value(inputsText),
        posteriorJson: Value(posterior),
        paramVersion: Value(params.version),
        engineVersion: Value(engineVersion),
      ),
    );
    await _db.caseRevisionDao.add(
      CaseRevisionsCompanion(
        farmId: Value(farmId),
        caseId: Value(row.id),
        inputsJson: Value(inputsText),
        posteriorJson: Value(posterior),
        paramVersion: Value(params.version),
        engineVersion: Value(engineVersion),
      ),
    );
    for (final old in await _recommendations(row.id)) {
      await _db.recommendationDao.softDelete(old.id);
    }
    final rows = _rows(result, inputs, params.plan);
    for (final r in rows) {
      await _db.recommendationDao.add(
        RecommendationsCompanion(
          farmId: Value(farmId),
          caseId: Value(row.id),
          rank: Value(r.rank),
          actionId: Value(r.action),
          eu: Value(r.eu),
          confidence: Value(r.confidence),
          planJson: Value(r.planJson),
        ),
      );
    }
    if (result.referral.fired.isNotEmpty) {
      final rules = Value(jsonEncode(ruleCodes(result.referral.fired)));
      final old = (await _db.referralDao.all())
          .where((r) => r.caseId == row.id)
          .firstOrNull;
      if (old == null) {
        await _db.referralDao.add(
          ReferralsCompanion(
            farmId: Value(farmId),
            caseId: Value(row.id),
            ruleIds: rules,
          ),
        );
      } else if (old.ruleIds != rules.value) {
        // A summary made or shared before no longer says why.
        await _db.referralDao.edit(
          old.id,
          ReferralsCompanion(
            ruleIds: rules,
            pdfPath: const Value(null),
            sharedAt: const Value(null),
          ),
        );
      }
    }
    await AuditLogWriter(_db).append(
      farmId: farmId,
      kind: caseAdviceKind,
      refId: row.id,
      paramVersion: params.version,
      payload: jsonEncode({
        'evidence': row.evidenceJson,
        'inputs': inputsText,
        'posterior': posterior,
        'recommendations': [
          for (final r in rows)
            {'rank': r.rank, 'action': r.action.code, 'plan': r.planJson},
        ],
      }),
    );
  }

  /// The recommendation rows of a result.
  List<
    ({
      int rank,
      ActionId action,
      double? eu,
      Confidence? confidence,
      String planJson,
    })
  >
  _rows(CaseAssessment a, CaseInputs inputs, PlanParams plan) {
    final values = jsonEncode(
      planValuesJson((
        cohortName: inputs.cohortName,
        startDate: inputs.startDate,
        liveBirds: inputs.liveBirds,
        checkDayFirst: plan.checkDayFirst,
        checkDayLast: plan.checkDayLast,
        successResidualPoints: plan.successResidualPoints,
      )),
    );
    return [
      for (final (i, o) in offeredActions(a).indexed)
        (
          rank: i + 1,
          action: o.action,
          eu: o.eu,
          confidence: a.confidence,
          planJson: values,
        ),
    ];
  }

  /// What the records and settings say about a case that was never assessed, as
  /// of its day.
  Future<CaseInputs> _facts(CaseRecord row, _Params params) async {
    final cohort = await _records.cohort(row.cohortId);
    final records = await _db.dailyRecordDao.forCohort(cohort.id);
    final thresholds = await _records.thresholds();
    final date = _dateOf(row);
    // Through the next day: its live count at the start is the count after
    // every movement of the case's day.
    final days = computeIndicators(
      cohort: (
        arrivalDate: cohort.arrivalDate,
        ageAtArrivalWk: cohort.ageAtArrivalWk,
        startCount: cohort.startCount,
        closedDate: null,
      ),
      records: [for (final r in records) dayInput(r)],
      through: date.add(_day),
      params: thresholds.indicators,
    );
    final feed = {
      for (final r in records)
        if (r.feedKg != null) r.date,
    };
    var unrecorded = 0;
    for (
      var d = date;
      !d.isBefore(cohort.arrivalDate) && !feed.contains(d);
      d = d.subtract(_day)
    ) {
      unrecorded++;
    }
    // The days before the case's day and from it on, some still to come.
    final window = params.plan.deathsWindowDays;
    var from = date.subtract(Duration(days: window - 1));
    if (from.isBefore(cohort.arrivalDate)) from = cohort.arrivalDate;
    final length = date.add(Duration(days: window)).difference(from).inDays;
    final farm = await _db.farmDao.current();
    return CaseInputs(
      startDate: _db.clock.today(),
      // A name that could read as advice is not stored: plans use the fallback.
      cohortName: cohortNameFits(cohort.name) ? cohort.name : '',
      ageWk: days.where((d) => d.date == date).firstOrNull?.ageWk,
      liveBirds: days.lastOrNull?.liveStart,
      eggPriceRp: farm?.eggPriceRp,
      feedPriceRp: farm?.feedPriceRp,
      deathsFrom: from,
      dailyDeaths: await _deaths(cohort.id, from, length),
      feedDaysUnrecorded: unrecorded,
    );
  }

  /// Deaths of [days] days from [from]; null for a day without the figure.
  Future<List<int?>> _deaths(String cohortId, DateTime from, int days) async {
    final deaths = {
      for (final r in await _db.dailyRecordDao.forCohort(cohortId))
        r.date: r.deaths,
    };
    return [for (var i = 0; i < days; i++) deaths[from.add(_day * i)]];
  }

  /// Throws [CaseNotJudged] if the params of a case do not load.
  Future<_Params> _loading(Future<_Params> Function() load) async {
    try {
      return await load();
    } on CaseNotJudged {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(CaseNotJudged(error), stack);
    }
  }

  Future<_Params> _activeParams() => _loading(() async {
    final versions = <ParamKind, int>{};
    for (final kind in [
      ParamKind.bn,
      ParamKind.actions,
      ParamKind.utility,
      ParamKind.plan,
    ]) {
      try {
        final active = await _store.active(kind);
        if (active != null) versions[kind] = active.row.version;
      } on FormatException catch (error, stack) {
        // Utility alone can be done without: a referral needs no ranking.
        if (kind != ParamKind.utility) rethrow;
        _log.error('utility params unusable', error, stack);
      }
    }
    return _load(versions);
  });

  Future<_Params> _storedParams(CaseRecord row) =>
      _loading(() => _load(paramVersions(row.paramVersion)));

  Future<_Params> _load(Map<ParamKind, int> versions) async {
    final bn = await _content<BnContent>(ParamKind.bn, versions);
    if (bn.$1.network == null) throw StateError('bn params without a network');
    final actions = await _content<ActionsContent>(ParamKind.actions, versions);
    final plan = await _content<PlanContent>(ParamKind.plan, versions);
    final utility = versions.containsKey(ParamKind.utility)
        ? await _content<UtilityContent>(ParamKind.utility, versions)
        : null;
    // K-03: an edited version is judged with its shipped base behind it.
    Future<T?> base<T extends ParamContent>(ParamKind kind) async {
      final number = versions[kind];
      if (number == null) return null;
      return (await _store.baseOf(kind, number))?.content as T?;
    }

    final bnBase = await base<BnContent>(ParamKind.bn);
    final utilityBase = await base<UtilityContent>(ParamKind.utility);
    return (
      shipped: bnBase == null && utilityBase == null
          ? null
          : (
              bn: (bnBase ?? bn.$1).network!,
              utility: (utilityBase ?? utility?.$1)?.utility,
            ),
      bn: bn.$1,
      catalog: actions.$1.catalog,
      utility: utility?.$1.utility,
      plan: plan.$1.plan,
      version: [bn.$2, actions.$2, ?utility?.$2, plan.$2].join(','),
    );
  }

  Future<(T, String)> _content<T extends ParamContent>(
    ParamKind kind,
    Map<ParamKind, int> versions,
  ) async {
    final number = versions[kind];
    final found = number == null ? null : await _store.version(kind, number);
    if (found == null) throw StateError('no ${kind.code} params');
    return (found.content as T, '${kind.code}:$number');
  }

  Future<CaseRecord> _row(String id) async =>
      await _db.caseDao.byId(id) ?? (throw StateError('no case $id'));

  Future<List<Recommendation>> _recommendations(String caseId) async =>
      (await (_db.recommendationDao.selectLive()
            ..where((t) => t.caseId.equals(caseId))
            ..orderBy([(t) => OrderingTerm(expression: t.rank)]))
          .get());

  DateTime _dateOf(CaseRecord row) =>
      row.alertDate ?? jakartaDate(row.openedAt);
}
