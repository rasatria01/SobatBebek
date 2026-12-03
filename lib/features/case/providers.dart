// R3 cases: the repository the case screens (T2-06) read and write through.
import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/case_service.dart';
import '../../data/database.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/voi.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';

final caseServiceProvider = FutureProvider<CaseService>((ref) async {
  final db = ref.watch(databaseProvider);
  final blocklist = ref.watch(blocklistProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return CaseService(db, farmId: farm!.id, blocklist: await blocklist);
});

/// Newest first; null lists the whole farm's.
final casesProvider = FutureProvider.autoDispose
    .family<List<CaseRecord>, String?>(
      (ref, cohortId) async =>
          (await ref.watch(caseServiceProvider.future))
              .cases(cohortId: cohortId),
    );

final caseViewProvider = FutureProvider.autoDispose.family<CaseView, String>(
  (ref, caseId) async => (await ref.watch(caseServiceProvider.future)).view(
    caseId,
    cohortFallback: lookupAppLocalizations(const Locale('id'))
        .caseCohortFallback,
  ),
);

final caseControllerProvider = Provider<CaseController>(CaseController.new);

/// The writes of a case; each refreshes what was read.
class CaseController {
  CaseController(this._ref);

  final Ref _ref;

  Future<void> answer(
    String caseId,
    EvidenceId question,
    QuestionAnswer answer,
  ) => _write((s) => s.answer(caseId, question, answer));

  /// Throws [CaseNotJudged] as [CaseService.reportSigns] does.
  Future<void> reportSigns(String caseId, ReportedSigns signs) =>
      _write((s) => s.reportSigns(caseId, signs));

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
