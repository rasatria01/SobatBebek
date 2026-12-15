// O-02 R4 (T3-08, D-4): the vet message in the chat, which replaces any advice
// about a batch that must go there or that a red flag still holds back, old
// answers included. It is also where such a hold gets its batch and the way to
// the signs screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/vet_card.dart';
import '../../data/case_service.dart';
import '../../domain/orchestrator/planner.dart' show shownCohortNameOr;
import '../../domain/reasoning/red_flags.dart';
import '../../l10n/app_localizations.dart';
import '../case/providers.dart';
import '../record/providers.dart';
import '../referral/referral_screen.dart';
import 'chat_controller.dart';
import 'chat_service.dart';
import 'replies.dart';

/// The name a batch is shown by.
String _cohortName(WidgetRef ref, AppLocalizations l10n, String? cohortId) =>
    shownCohortNameOr(
      ref
          .watch(cohortsProvider)
          .value
          ?.where((s) => s.cohort.id == cohortId)
          .firstOrNull
          ?.cohort
          .name,
      ref.watch(blocklistProvider).value,
      l10n.caseCohortFallback,
    );

/// R4: the signs screen of [caseId], with [flags] ticked; without a case, the
/// referral itself. The router and navigator are taken before any wait.
Future<void> openSigns(
  GoRouter router,
  NavigatorState navigator, {
  String? caseId,
  Set<RedFlag> flags = const {},
}) {
  if (caseId != null) {
    return router.push<void>('/cases/$caseId/signs', extra: flags);
  }
  return navigator.push(
    MaterialPageRoute<void>(
      builder: (context) => ReferralScreen(
        note: flags.contains(RedFlag.suddenDeath)
            ? AppLocalizations.of(context).signsDeathFound
            : null,
      ),
    ),
  );
}

/// R4: the vet message, with the ways to record what was seen. While a hold is
/// in force it names its batch and leads to the signs screen, or asks which
/// batch is meant.
class VetReply extends ConsumerWidget {
  const VetReply(this.entry, {super.key});

  final VetEntry entry;

  Hold? _hold(List<Hold> holds) {
    if (entry.holdId case final id?) {
      return holds.where((h) => h.id == id).firstOrNull;
    }
    // A reply that a hold of another message caused.
    if (entry.cohortId == null && entry.caseId != null) return null;
    return holds.where((h) => holdCovers(h, entry.cohortId)).firstOrNull;
  }

  Future<void> _signs(
    BuildContext context,
    WidgetRef ref,
    Hold? hold,
    String cohortId,
  ) async {
    // Taken now: the card may be gone once the hold has its batch.
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final chat = ref.read(chatProvider.notifier);
    final id = hold == null
        ? await chat.signsCaseOf(cohortId)
        : hold.cohortId == cohortId && hold.caseId != null
        ? hold.caseId
        : await chat.signsFor(hold.id, cohortId);
    // No case: the vet either way.
    await openSigns(
      router,
      navigator,
      caseId: id,
      flags: hold?.flags ?? const <RedFlag>{},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final VetEntry(
      :cohortId,
      :caseId,
      :flags,
      :holdId,
      :unjudged,
      :unsent,
      :fromVoice,
    ) = entry;
    final holds = ref.watch(holdsProvider).value ?? const <Hold>[];
    final hold = _hold(holds);
    final of = hold == null ? cohortId : hold.cohortId;
    // Its buttons wait while a message is being taken.
    final idle = !(ref.watch(chatProvider).value?.busy ?? false);
    // Any hold of the batch: saving the signs alone would not be enough.
    final awaits =
        hold != null &&
        holds.any((h) => h.cohortId == hold.cohortId && h.awaitsDeaths);
    final deaths = (hold?.flags ?? flags).contains(RedFlag.suddenDeath);

    Widget report(VoidCallback onPressed) => OutlinedButton(
      onPressed: idle ? onPressed : null,
      child: Text(l10n.signsReport),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VetCard([unjudged ? l10n.caseNotJudged : l10n.referralMessage]),
        if (hold != null) ...[
          const SizedBox(height: 8),
          Text(
            of == null
                ? [
                    l10n.chatHeldAll,
                    if (awaits) l10n.chatHeldAllDeaths,
                  ].join(' ')
                : awaits
                ? l10n.chatHeldDeaths(_cohortName(ref, l10n, of))
                : l10n.chatHeld(_cohortName(ref, l10n, of)),
          ),
        ],
        if (unsent) ...[
          const SizedBox(height: 8),
          Text(fromVoice ? l10n.voiceNotSent : l10n.chatNotSent),
        ],
        if (deaths) ...[
          const SizedBox(height: 8),
          Text(l10n.signsDeathFound),
          if (of != null)
            OutlinedButton(
              onPressed: idle ? () => context.push('/cohorts/$of/day') : null,
              child: Text(l10n.signsRecordDeaths),
            ),
        ],
        if (hold != null && of != null)
          report(() => _signs(context, ref, hold, of))
        else if (hold != null)
          for (final s in ref.watch(cohortsProvider).value ?? const [])
            if (s.cohort.closedAt == null)
              OutlinedButton(
                onPressed: idle
                    ? () => _signs(context, ref, hold, s.cohort.id)
                    : null,
                child: Text(_cohortName(ref, l10n, s.cohort.id)),
              )
            else
              const SizedBox.shrink()
        // A hold that was dealt with leaves the way to its case.
        else if (caseId != null && (flags.isEmpty || holdId != null))
          CaseButton(caseId, enabled: idle)
        else if (caseId != null)
          report(() => context.push('/cases/$caseId/signs', extra: flags))
        else if (flags.isEmpty && holdId == null && cohortId != null)
          report(() => _signs(context, ref, null, cohortId)),
      ],
    );
  }
}

/// Advice about a batch, gone as soon as a hold covers it or any of its cases
/// sends to the vet (R4), or if that cannot be told.
class Unreferred extends ConsumerWidget {
  const Unreferred(this.cohortId, {required this.child, super.key});

  final String cohortId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unjudged = ref.watch(unjudgedCasesProvider);
    final read = ref.watch(casesProvider(cohortId));
    final holds = ref.watch(holdsProvider);
    if (read.hasError || holds.hasError) return VetCard([l10n.casesNotOpened]);
    final cases = read.value;
    final held = holds.value;
    if (cases == null || held == null) return const LinearProgressIndicator();
    if (held.where((h) => holdCovers(h, cohortId)).firstOrNull case final h?) {
      return VetReply(
        VetEntry(cohortId: cohortId, holdId: h.id, flags: h.flags),
      );
    }
    final vet = cases.where((c) => sendsToVet(c, unjudged)).firstOrNull;
    return vet == null ? child : VetReply(VetEntry(caseId: vet.id));
  }
}
