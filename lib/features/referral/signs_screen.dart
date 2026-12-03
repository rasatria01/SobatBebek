// R4 referral (R-04): the farmer reports red-flag signs, or asks for treatment
// advice, from a pick list. Anything ticked sends the farmer to a vet, whether
// or not the app can judge the case. What is not ticked stays unasked, not "no".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../l10n/app_localizations.dart';
import '../case/providers.dart';
import '../record/widgets.dart';
import 'referral_screen.dart';

enum _Sign { nerve, bleeding, breathing, treatment }

class SignsScreen extends ConsumerStatefulWidget {
  const SignsScreen(this.caseId, {super.key});

  final String caseId;

  @override
  ConsumerState<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends ConsumerState<SignsScreen> {
  final _picked = <_Sign>{};
  bool _busy = false;

  /// Set once a report failed: whether it was not even saved.
  bool? _unsaved;

  Future<void> _send() async {
    setState(() => _busy = true);
    bool? told(_Sign sign) => _picked.contains(sign) ? true : null;
    try {
      await ref.read(caseControllerProvider).reportSigns(widget.caseId, (
        nerve: told(_Sign.nerve),
        bleeding: told(_Sign.bleeding),
        breathing: told(_Sign.breathing),
        asksForTreatment: told(_Sign.treatment),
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
    return FormScaffold(
      title: l10n.signsReport,
      buttonLabel: l10n.signsSend,
      onPressed: _busy || _picked.isEmpty ? null : _send,
      children: [
        Text(l10n.signsIntro),
        const SizedBox(height: 8),
        for (final sign in _Sign.values)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(switch (sign) {
              _Sign.nerve => l10n.signNerve,
              _Sign.bleeding => l10n.signBleeding,
              _Sign.breathing => l10n.signBreathing,
              _Sign.treatment => l10n.signTreatment,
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
