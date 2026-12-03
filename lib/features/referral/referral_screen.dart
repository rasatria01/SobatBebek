// R4 referral (R-04): the vet or Puskeswan message, shown before anything else
// of a referred case. Only the A4 action may stand beside it: no ranking, no
// likely causes, no other advice.
import 'package:material_ui/material_ui.dart';

import '../../data/case_service.dart';
import '../../l10n/app_localizations.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({
    super.key,
    this.sameDay = false,
    this.vetAction,
    this.header,
    this.note,
    this.onRetry,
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
            if (vetAction case final action?) ...[
              const SizedBox(height: 16),
              Text(action.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(action.plan),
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
