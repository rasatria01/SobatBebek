// O-05 decisions: what the screens read and the one write.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/decision_service.dart';
import '../../domain/reasoning/catalog.dart';
import '../../domain/record_types.dart';
import '../case/providers.dart';
import '../record/providers.dart';

final decisionServiceProvider = FutureProvider<DecisionService>((ref) async {
  final db = ref.watch(databaseProvider);
  final blocklist = ref.watch(blocklistProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return DecisionService(db, farmId: farm!.id, blocklist: await blocklist);
});

/// Whether anything of the cohort sends to the vet (R4), as the case screen
/// judges it: what the app holds unsaved included.
bool _vet(List<CaseRecord> cases, String cohortId, Unjudged unjudged) =>
    cases.any((c) => c.cohortId == cohortId && sendsToVet(c, unjudged));

/// The decision of a case, and whether it takes one.
typedef CaseDecision = ({DecisionView? made, bool open});

final caseDecisionProvider = FutureProvider.autoDispose
    .family<CaseDecision, String>((ref, caseId) async {
      keepCasesFresh(ref);
      final unjudged = ref.watch(unjudgedCasesProvider);
      final service = await ref.watch(decisionServiceProvider.future);
      final cases = await (await ref.watch(caseServiceProvider.future)).cases();
      final row = cases.where((c) => c.id == caseId).firstOrNull;
      return (
        made: await service.view(caseId),
        open:
            row != null &&
            !_vet(cases, row.cohortId, unjudged) &&
            await service.takesDecision(row),
      );
    });

final decisionControllerProvider = Provider<DecisionController>(
  DecisionController.new,
);

class DecisionController {
  DecisionController(this._ref);

  final Ref _ref;

  /// Throws as [DecisionService.decide] does.
  Future<void> decide(
    String caseId, {
    required DecisionChoice choice,
    required ActionId action,
    String? reason,
  }) async {
    try {
      final cases = await (await _ref.read(caseServiceProvider.future)).cases();
      final row = cases.where((c) => c.id == caseId).firstOrNull;
      if (row == null ||
          _vet(cases, row.cohortId, _ref.read(unjudgedCasesProvider))) {
        throw StateError('case $caseId takes no decision');
      }
      await (await _ref.read(decisionServiceProvider.future))
          .decide(caseId, choice: choice, action: action, reason: reason);
    } finally {
      _ref
        ..invalidate(caseDecisionProvider)
        ..invalidate(casesProvider)
        ..invalidate(caseViewProvider);
      unawaited(_ref.read(recordControllerProvider).recompute());
    }
  }
}
