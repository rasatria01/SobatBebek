// K4, K-05 (T5-01): what the proposals screen reads and its three writes.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/proposal_service.dart';
import '../../domain/reasoning/proposals.dart';
import '../decisions/providers.dart';
import '../record/providers.dart';
import 'providers.dart';

final proposalServiceProvider = FutureProvider<ProposalService>((ref) async {
  final decisions = await ref.watch(decisionServiceProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return ProposalService(
    ref.watch(databaseProvider),
    farmId: farm!.id,
    blocklist: await ref.watch(blocklistProvider.future),
    evidence: decisions.countedOutcomes,
  );
});

/// What the screen shows: the open proposals and the approval that can be taken
/// back.
typedef ProposalList = ({List<Proposal> open, Approval? approval});

final proposalsProvider = FutureProvider.autoDispose<ProposalList>((ref) async {
  // An edit in the expert settings changes the values in use.
  ref.watch(paramChangesProvider);
  final service = await ref.watch(proposalServiceProvider.future);
  return (
    open: await service.proposals(),
    approval: await service.lastApproval(),
  );
});

final proposalControllerProvider = Provider<ProposalController>(
  ProposalController.new,
);

class ProposalController {
  ProposalController(this._ref);

  final Ref _ref;

  /// StateError if the counts no longer support [proposal].
  Future<void> approve(Proposal proposal) =>
      _write((service) => service.approve(proposal));

  Future<void> decline(Proposal proposal) =>
      _write((service) => service.decline(proposal));

  /// FormatException if the version before cannot be used any more.
  Future<void> revert(Approval shown) =>
      _write((service) => service.revert(shown));

  /// Under the record write, which also starts the daily run: judged cases keep
  /// their versions, everything else reads the new numbers.
  Future<void> _write(
    Future<void> Function(ProposalService service) action,
  ) async {
    final service = await _ref.read(proposalServiceProvider.future);
    try {
      await _ref.read(recordControllerProvider).write((_) => action(service));
    } finally {
      _ref
        ..invalidate(proposalsProvider)
        ..invalidate(kindFormProvider)
        ..invalidate(paramChangesProvider);
    }
  }
}
