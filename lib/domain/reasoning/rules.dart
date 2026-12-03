// K3 rules (K-04), run before ranking: they remove candidate actions. They are
// code, so no setting can disable one.
//
// A condition that cannot be told (null) removes the action: A3 and A5 are only
// offered on positive evidence.

import '../record_types.dart';
import 'catalog.dart';

enum ActionRule implements Coded {
  referralOnly('referral_only'), // a referred case keeps only A4 and A6
  needsSuddenFeedChange('needs_sudden_feed_change'), // A3: E9 abnormal
  needsEndOfCycle('needs_end_of_cycle'); // A5: past the end-of-cycle age

  const ActionRule(this.code);

  @override
  final String code;
}

typedef RuledActions = ({
  List<CatalogAction> allowed, // in catalog order, not ranked
  Map<ActionId, ActionRule> blocked, // for the audit log
});

const _withReferral = {ActionId.a4, ActionId.a6};

/// [suddenFeedChange] is E9, [ageWk] the cohort's age in completed weeks,
/// [referred] the outcome of the referral gate.
RuledActions applyRules(
  ActionCatalog catalog, {
  required bool? suddenFeedChange,
  required int? ageWk,
  required bool referred,
}) {
  final allowed = <CatalogAction>[];
  final blocked = <ActionId, ActionRule>{};
  for (final action in catalog.actions) {
    final rule = referred && !_withReferral.contains(action.id)
        ? ActionRule.referralOnly
        : switch (action.id) {
            ActionId.a3 when suddenFeedChange != true =>
              ActionRule.needsSuddenFeedChange,
            ActionId.a5
                when ageWk == null || ageWk <= catalog.endOfCycleAgeWk =>
              ActionRule.needsEndOfCycle,
            _ => null,
          };
    if (rule == null) {
      allowed.add(action);
    } else {
      blocked[action.id] = rule;
    }
  }
  return (allowed: allowed, blocked: blocked);
}
