// R4 referral (R-04): the farmer reports red-flag signs, or asks for treatment
// advice, from a pick list. Anything ticked sends the farmer to a vet, whether
// or not the app can judge the case. What is not ticked stays unasked, not "no".
// What a message seemed to say (M-03) comes ticked, with the vet message above:
// the case takes it only once the farmer saves it. A death it mentioned has no
// box: the farmer is asked to record the count, which the gate reads.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../l10n/app_localizations.dart';
import '../case/providers.dart';
import '../record/widgets.dart';
import 'referral_screen.dart';

/// The red flags the farmer can tick. Sudden deaths are read from the records.
const _signs = [
  RedFlag.nerve,
  RedFlag.bleeding,
  RedFlag.breathing,
  RedFlag.asksForTreatment,
];

class SignsScreen extends ConsumerStatefulWidget {
  const SignsScreen(this.caseId, {this.suggested = const {}, super.key});

  final String caseId;

  /// Found in a message, still to be confirmed.
  final Set<RedFlag> suggested;

  @override
  ConsumerState<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends ConsumerState<SignsScreen> {
  late final _picked = widget.suggested.where(_signs.contains).toSet();
  bool _busy = false;

  /// Set once a report failed: whether it was not even saved.
  bool? _unsaved;

  Future<void> _send() async {
    setState(() => _busy = true);
    bool? told(RedFlag sign) => _picked.contains(sign) ? true : null;
    try {
      await ref.read(caseControllerProvider).reportSigns(widget.caseId, (
        nerve: told(RedFlag.nerve),
        bleeding: told(RedFlag.bleeding),
        breathing: told(RedFlag.breathing),
        asksForTreatment: told(RedFlag.asksForTreatment),
      ));
      // The case now shows its referral.
      if (mounted) context.pop();
      return;
    } on CaseNotJudged catch (error, stack) {
      Logger().error('signs not judged', error, stack);
      _unsaved = false;
    } catch (error, stack) {
      Logger().error('signs not saved', error, stack);
      _unsaved = true;
    }
    // The vet either way.
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_unsaved case final unsaved?) {
      return ReferralScreen(
        note: unsaved ? l10n.signsNotSaved : l10n.caseReportNotJudged,
        onRetry: unsaved ? _send : null,
      );
    }
    // Not read, the vet message and the words still stand.
    final cohortId = widget.suggested.contains(RedFlag.suddenDeath)
        ? ref.watch(caseViewProvider(widget.caseId)).value?.row.cohortId
        : null;
    return FormScaffold(
      title: l10n.signsReport,
      buttonLabel: l10n.signsSend,
      onPressed: _busy || _picked.isEmpty ? null : _send,
      children: [
        if (widget.suggested.isNotEmpty) ...[
          VetCard([l10n.referralMessage]),
          const SizedBox(height: 12),
        ],
        if (widget.suggested.any(_signs.contains)) ...[
          Text(l10n.signsSuggested),
          const SizedBox(height: 12),
        ],
        if (widget.suggested.contains(RedFlag.suddenDeath)) ...[
          Text(l10n.signsDeathFound),
          if (cohortId != null)
            OutlinedButton(
              onPressed: () => context.push('/cohorts/$cohortId/day'),
              child: Text(l10n.signsRecordDeaths),
            ),
          const SizedBox(height: 12),
        ],
        Text(l10n.signsIntro),
        const SizedBox(height: 8),
        for (final sign in _signs)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(switch (sign) {
              RedFlag.nerve => l10n.signNerve,
              RedFlag.bleeding => l10n.signBleeding,
              RedFlag.breathing => l10n.signBreathing,
              _ => l10n.signTreatment,
            }),
            value: _picked.contains(sign),
            onChanged: _busy
                ? null
                : (on) => setState(
                    () => on! ? _picked.add(sign) : _picked.remove(sign),
                  ),
          ),
      ],
    );
  }
}
