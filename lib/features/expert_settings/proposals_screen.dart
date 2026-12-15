// K4, K-05 (T5-01): changes proposed from outcomes. Each proposal says what was
// tried, in how many cases it worked, the value now and the suggested one, and
// is approved or declined on its own; nothing changes before an approval. An
// approval is a new version of the action numbers, and the last one can be taken
// back.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../core/logger.dart';
import '../../domain/reasoning/proposals.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'labels.dart';
import 'proposals_providers.dart';

class ProposalsScreen extends ConsumerWidget {
  const ProposalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return whenReady(
      context,
      ref.watch(proposalsProvider),
      (list) => Scaffold(
        appBar: ScreenHeader(l10n.proposalsTitle),
        body: ScreenBody(
          children: [
            Text(l10n.proposalsIntro),
            if (list.open.isEmpty)
              Text(l10n.proposalsEmpty)
            else
              for (final proposal in list.open) _ProposalCard(proposal),
            if (list.approval != null) _RevertCard(list.approval!.path),
          ],
        ),
      ),
    );
  }
}

class _ProposalCard extends ConsumerWidget {
  const _ProposalCard(this.proposal);

  final Proposal proposal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final field = valueField(l10n, ParamKind.utility, proposal.path);
    final controller = ref.read(proposalControllerProvider);
    return SectionCard(
      title: field.label,
      children: [
        Text(l10n.proposalEvidence(proposal.cases, proposal.recovered)),
        Text(
          l10n.expertOldNew(
            valueText(l10n, field, proposal.current),
            valueText(l10n, field, proposal.proposed),
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(field.section, style: Theme.of(context).textTheme.bodySmall),
        if (proposal.capped) Text(l10n.proposalCapped),
        Text(l10n.proposalWhy),
        Text(l10n.expertSuiteUnaffected),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _run(
                  context,
                  () => controller.decline(proposal),
                  l10n.proposalDeclined,
                ),
                child: Text(l10n.proposalDecline),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => _run(
                  context,
                  () => controller.approve(proposal),
                  l10n.proposalApproved,
                ),
                child: Text(l10n.proposalApprove),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RevertCard extends ConsumerWidget {
  const _RevertCard(this.path);

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final field = valueField(l10n, ParamKind.utility, path);
    return SectionCard(
      title: l10n.proposalLastTitle,
      children: [
        Text(l10n.proposalLastBody(field.label)),
        OutlinedButton(
          onPressed: () => _run(
            context,
            ref.read(proposalControllerProvider).revert,
            l10n.proposalReverted,
          ),
          child: Text(l10n.proposalRevert),
        ),
      ],
    );
  }
}

/// Runs [action] and tells the farmer how it went. A proposal the counts no
/// longer support, or a version that cannot be used again, is said in words and
/// the list is read anew by the controller.
Future<void> _run(
  BuildContext context,
  Future<void> Function() action,
  String done,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  String? said;
  try {
    await action();
    said = done;
  } on StateError {
    said = l10n.proposalChanged;
  } on FormatException {
    said = l10n.proposalNotRevertible;
  } catch (error, stack) {
    Logger().error('proposal not saved', error, stack);
    said = l10n.saveFailed;
  }
  messenger.showSnackBar(SnackBar(content: Text(said)));
}
