// R4 referral (R-04): the vet or Puskeswan message, shown before anything else
// of a referred case. Only the A4 action may stand beside it: no ranking, no
// likely causes, no other advice. The summary for the vet (T2-07 · O-04) is
// shared from here.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../l10n/app_localizations.dart';
import 'pdf/referral_share.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({
    super.key,
    this.sameDay = false,
    this.vetAction,
    this.header,
    this.note,
    this.onRetry,
    this.shareCaseId,
    this.action,
  });

  /// Many birds died suddenly: also contact Puskeswan or Dinas today.
  final bool sameDay;

  /// The case's A4, if it has a result.
  final CaseAction? vetAction;
  final String? header;

  /// Why the app could not say more.
  final String? note;

  /// Sends signs that were not saved again.
  final Future<void> Function()? onRetry;

  /// The referred case a summary can be shared of.
  final String? shareCaseId;

  /// The way to deal with a red flag that holds advice back (O-02).
  final ({String label, VoidCallback onPressed})? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.referralChannel)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final text in [?header, ?note])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(text),
              ),
            VetCard([if (sameDay) l10n.referralSameDay, l10n.referralMessage]),
            if (onRetry case final retry?) ...[
              const SizedBox(height: 12),
              _RetryButton(retry),
            ],
            if (action case final held?) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: held.onPressed, child: Text(held.label)),
            ],
            if (vetAction case final action?) ...[
              const SizedBox(height: 16),
              Text(action.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(action.plan),
            ],
            if (shareCaseId case final id?) ...[
              const SizedBox(height: 16),
              _ShareButton(id),
              const SizedBox(height: 4),
              Text(l10n.referralShareNote, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _RetryButton extends StatefulWidget {
  const _RetryButton(this.retry);

  final Future<void> Function() retry;

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    await widget.retry();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _busy ? null : _send,
    child: Text(AppLocalizations.of(context).signsRetry),
  );
}

class _ShareButton extends ConsumerStatefulWidget {
  const _ShareButton(this.caseId);

  final String caseId;

  @override
  ConsumerState<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends ConsumerState<_ShareButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(referralPdfControllerProvider);
    setState(() => _busy = true);
    String said;
    try {
      said = switch (await controller.share(widget.caseId)) {
        ShareResultStatus.success => l10n.referralShared,
        ShareResultStatus.dismissed => l10n.referralNotShared,
        ShareResultStatus.unavailable => l10n.referralShareUnknown,
      };
    } catch (error, stack) {
      Logger().error('referral summary not shared', error, stack);
      said = l10n.referralShareFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 8), content: Text(said)),
      );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _share,
    icon: const Icon(Icons.share),
    label: Text(AppLocalizations.of(context).referralShare),
  );
}

/// A message that sends the farmer to a vet, set apart from everything else.
class VetCard extends StatelessWidget {
  const VetCard(this.messages, {super.key});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.medical_services, color: colors.onErrorContainer),
            for (final message in messages) ...[
              const SizedBox(height: 12),
              Text(
                message,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
