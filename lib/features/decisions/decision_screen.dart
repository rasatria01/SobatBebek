// O-05 decision screen: the farmer accepts, changes or rejects the top action
// of a case, with an optional reason in their own words. A cohort sent to a vet
// (R4) gets no plan to accept: the referral screen shows instead.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_header.dart';
import '../../core/logger.dart';
import '../../data/decision_service.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_screen.dart';
import '../case/providers.dart';
import '../record/widgets.dart';
import '../referral/referral_screen.dart';
import 'decision_section.dart';
import 'providers.dart';

class DecisionScreen extends ConsumerStatefulWidget {
  const DecisionScreen(this.caseId, {super.key});

  final String caseId;

  @override
  ConsumerState<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends ConsumerState<DecisionScreen> {
  final _reason = TextEditingController();
  DecisionChoice? _choice;
  bool _busy = false;
  String? _warning;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const loading = Scaffold(body: Center(child: CircularProgressIndicator()));
    // Never a bare failure: this may be a referred case (R4).
    Widget unread(Object error, StackTrace stack, String note) {
      Logger().error('decision screen not read', error, stack);
      return ReferralScreen(note: note);
    }

    final read = ref.watch(caseViewProvider(widget.caseId));
    if (read.error case final error?) {
      return unread(error, read.stackTrace!, l10n.caseNotOpened);
    }
    final view = read.value;
    if (view == null) return loading;
    final cohort = ref.watch(casesProvider(view.row.cohortId));
    final unjudged = ref.watch(unjudgedCasesProvider);
    // The case screen says why, and offers what a referral offers.
    if (cohort.hasError ||
        [view.row, ...?cohort.value].any((c) => sendsToVet(c, unjudged))) {
      return CaseScreen(widget.caseId);
    }
    final asked = ref.watch(caseDecisionProvider(widget.caseId));
    if (asked.error case final error?) {
      return unread(error, asked.stackTrace!, l10n.decisionNotRead);
    }
    final decision = asked.value;
    if (!cohort.hasValue || decision == null) return loading;
    final top = view.actions.firstOrNull;
    if (!decision.open || top == null) {
      return Scaffold(
        appBar: ScreenHeader(l10n.decisionTitle),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.decisionStale),
        ),
      );
    }

    Future<void> save() async {
      setState(() {
        _busy = true;
        _warning = null;
      });
      final messenger = ScaffoldMessenger.of(this.context);
      try {
        await ref
            .read(decisionControllerProvider)
            .decide(
              widget.caseId,
              choice: _choice!,
              action: top.action,
              reason: _reason.text,
            );
        if (mounted) this.context.pop();
        return;
      } on ReasonRefused {
        _warning = l10n.decisionRefused;
      } on StateError catch (error, stack) {
        // The case changed meanwhile: it shows what holds now.
        Logger().error('case takes no decision', error, stack);
        messenger.showSnackBar(SnackBar(content: Text(l10n.decisionStale)));
        if (mounted) this.context.pop();
        return;
      } catch (error, stack) {
        Logger().error('decision not saved', error, stack);
        _warning = l10n.saveFailed;
      }
      if (mounted) setState(() => _busy = false);
    }

    final question = _choice == DecisionChoice.modify
        ? l10n.decisionChange
        : l10n.decisionReason;
    return FormScaffold(
      title: l10n.decisionTitle,
      buttonLabel: l10n.decisionSave,
      onPressed: _busy || _choice == null ? null : save,
      warnings: [?_warning],
      children: [
        Text(top.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(top.plan),
        const SizedBox(height: 12),
        Text(l10n.decisionOnce),
        RadioGroup<DecisionChoice>(
          groupValue: _choice,
          onChanged: (choice) => setState(() => _choice = choice),
          child: Column(
            children: [
              for (final choice in DecisionChoice.values)
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(choiceText(l10n, choice)),
                  value: choice,
                  enabled: !_busy,
                ),
            ],
          ),
        ),
        // Above the field, not a floating label, so that it wraps.
        ExcludeSemantics(child: Text(question)),
        const SizedBox(height: 4),
        Semantics(
          label: question,
          child: TextField(
            controller: _reason,
            enabled: !_busy,
            maxLength: maxReasonLength,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(),
          ),
        ),
      ],
    );
  }
}
