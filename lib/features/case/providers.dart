// R3 cases: the repository the case screens (T2-06) read and write through.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart' show AppLifecycleListener, Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/reasoning/voi.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';

final caseServiceProvider = FutureProvider<CaseService>((ref) async {
  final db = ref.watch(databaseProvider);
  final blocklist = ref.watch(blocklistProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return CaseService(db, farmId: farm!.id, blocklist: await blocklist);
});

/// Reads again when a case changes, and on coming back to the app: the
/// background job writes from outside it.
void keepCasesFresh(Ref ref) {
  final db = ref.watch(databaseProvider);
  final changes = db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          db.cases,
          db.recommendations,
          db.decisions,
          db.outcomes,
          // The holds of red flags (O-02).
          db.messages,
        ]),
      )
      .listen((_) => ref.invalidateSelf());
  final resume = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    unawaited(changes.cancel());
    resume.dispose();
  });
}

/// Newest first; null lists the whole farm's.
final casesProvider = FutureProvider.autoDispose
    .family<List<CaseRecord>, String?>((ref, cohortId) async {
      keepCasesFresh(ref);
      try {
        return await (await ref.watch(caseServiceProvider.future))
            .cases(cohortId: cohortId);
      } catch (error, stack) {
        Logger().error('cases not read', error, stack);
        rethrow;
      }
    });

/// R4 (O-02): the red flags not dealt with yet, which hold advice back.
final holdsProvider = FutureProvider.autoDispose<List<Hold>>((ref) async {
  keepCasesFresh(ref);
  // A death count can end the wait of a hold.
  final db = ref.watch(databaseProvider);
  final records = db
      .tableUpdates(TableUpdateQuery.onTable(db.dailyRecords))
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(() => unawaited(records.cancel()));
  try {
    return await (await ref.watch(caseServiceProvider.future)).holds();
  } catch (error) {
    Logger().error('holds not read: ${error.runtimeType}');
    rethrow;
  }
});

final caseViewProvider = FutureProvider.autoDispose.family<CaseView, String>((
  ref,
  caseId,
) async {
  keepCasesFresh(ref);
  return (await ref.watch(caseServiceProvider.future)).view(
    caseId,
    cohortFallback: lookupAppLocalizations(const Locale('id'))
        .caseCohortFallback,
  );
});

/// The day whose data opened the case.
DateTime caseDate(CaseRecord row) => row.alertDate ?? jakartaDate(row.openedAt);

/// Cases whose report or answer the app could not take in, kept while the app
/// runs so that they still send to the vet (R4). A value holds signs that were
/// not saved and must be sent again.
final unjudgedCasesProvider = NotifierProvider<UnjudgedCases, Unjudged>(
  UnjudgedCases.new,
);

typedef Unjudged = Map<String, ReportedSigns?>;

class UnjudgedCases extends Notifier<Unjudged> {
  @override
  Unjudged build() => const {};

  void keep(String caseId, ReportedSigns? unsaved) =>
      state = {...state, caseId: unsaved};
}

/// Whether the farmer must be sent to a vet (R4): the case is referred, a red
/// flag was reported that no result has taken in yet, or the case is in
/// [unjudged]. Signs that cannot be read count as reported.
bool sendsToVet(CaseRecord row, Unjudged unjudged) {
  if (row.status == CaseStatus.referred || unjudged.containsKey(row.id)) {
    return true;
  }
  return redFlagReported(row.signsJson);
}

/// [cases] with those that send to the vet first, so that a newer case never
/// hides one.
List<CaseRecord> vetFirst(List<CaseRecord> cases, Unjudged unjudged) => [
  for (final c in cases)
    if (sendsToVet(c, unjudged)) c,
  for (final c in cases)
    if (!sendsToVet(c, unjudged)) c,
];

/// Whether the stored result of a case asks for the same day contact.
bool asksSameDay(CaseRecord row) {
  final stored = row.posteriorJson;
  if (stored == null) return false;
  try {
    return assessmentFromJson(jsonDecode(stored)).referral.sameDayContact;
  } on FormatException {
    return false;
  }
}

final caseControllerProvider = Provider<CaseController>(CaseController.new);

/// The writes of a case; each refreshes what was read.
class CaseController {
  CaseController(this._ref);

  final Ref _ref;

  /// Throws as [CaseService.answer] does.
  Future<void> answer(
    String caseId,
    EvidenceId question,
    QuestionAnswer answer,
  ) async {
    try {
      await _write((s) => s.answer(caseId, question, answer));
    } on CaseNotJudged {
      _keep(caseId, _unsaved(caseId));
      rethrow;
    }
  }

  /// The holds shown with signs that are not saved yet, by case.
  final _shown = <String, Set<String>>{};

  /// Throws as [CaseService.reportSigns] does. Signs not saved before are sent
  /// along, with the holds they were shown with.
  Future<void> reportSigns(
    String caseId,
    ReportedSigns signs, {
    Set<String> shown = const {},
  }) async {
    final all = mergeSigns(_unsaved(caseId) ?? noSigns, signs);
    final holds = _shown[caseId] = {...?_shown[caseId], ...shown};
    try {
      await _write((s) => s.reportSigns(caseId, all, shown: holds));
      _shown.remove(caseId);
      if (_ref.read(unjudgedCasesProvider).containsKey(caseId)) {
        _keep(caseId, null);
      }
    } on CaseNotJudged {
      _keep(caseId, null);
      rethrow;
    } catch (_) {
      _keep(caseId, all);
      rethrow;
    }
  }

  ReportedSigns? _unsaved(String caseId) =>
      _ref.read(unjudgedCasesProvider)[caseId];

  void _keep(String caseId, ReportedSigns? unsaved) =>
      _ref.read(unjudgedCasesProvider.notifier).keep(caseId, unsaved);

  Future<void> _write(Future<void> Function(CaseService s) action) async {
    try {
      await action(await _ref.read(caseServiceProvider.future));
    } finally {
      _refresh();
      // The daily run raises a referral warning that has become due.
      unawaited(_ref.read(recordControllerProvider).recompute());
    }
  }

  void _refresh() => _ref
    ..invalidate(holdsProvider)
    ..invalidate(casesProvider)
    ..invalidate(caseViewProvider);
}
