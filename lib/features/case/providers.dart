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
void _keepFresh(Ref ref) {
  final db = ref.watch(databaseProvider);
  final changes = db
      .tableUpdates(
        TableUpdateQuery.onAllTables([db.cases, db.recommendations]),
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
      _keepFresh(ref);
      try {
        return await (await ref.watch(caseServiceProvider.future))
            .cases(cohortId: cohortId);
      } catch (error, stack) {
        Logger().error('cases not read', error, stack);
        rethrow;
      }
    });

final caseViewProvider = FutureProvider.autoDispose.family<CaseView, String>((
  ref,
  caseId,
) async {
  _keepFresh(ref);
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
  final stored = row.signsJson;
  if (stored == null) return false;
  try {
    final s = signsFromJson(jsonDecode(stored));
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

  /// Throws as [CaseService.reportSigns] does. Signs not saved before are sent
  /// along.
  Future<void> reportSigns(String caseId, ReportedSigns signs) async {
    final all = mergeSigns(_unsaved(caseId) ?? noSigns, signs);
    try {
      await _write((s) => s.reportSigns(caseId, all));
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
    ..invalidate(casesProvider)
    ..invalidate(caseViewProvider);
}
