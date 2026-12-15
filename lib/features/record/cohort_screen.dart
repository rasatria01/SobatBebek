// P1 cohorts and events (D-01, D-03): one cohort, its event log and closing.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/section_title.dart';
import '../../data/database.dart';
import '../../data/record_store.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../cage/cohort_cages.dart';
import '../cage/providers.dart';
import '../case/case_tile.dart';
import 'event_screen.dart';
import 'providers.dart';
import 'widgets.dart';

class CohortScreen extends ConsumerWidget {
  const CohortScreen(this.cohortId, {super.key});

  final String cohortId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(cohortsProvider),
    (all) => whenReady(
      context,
      ref.watch(eventsProvider(cohortId)),
      (events) => _build(context, ref, all, events),
    ),
  );

  Widget _build(
    BuildContext context,
    WidgetRef ref,
    List<CohortSummary> all,
    List<FarmEvent> events,
  ) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final names = {for (final s in all) s.cohort.id: s.cohort.name};
    final cages = {
      for (final c
          in ref.watch(cageDataProvider).value?.everyCage.values ?? <Cage>[])
        c.id: c.name,
    };
    final s = all.firstWhere((s) => s.cohort.id == cohortId);
    final open = s.cohort.closedAt == null;
    return Scaffold(
      appBar: ScreenHeader(s.cohort.name),
      body: ScreenBody(
        children: [
          SectionCard(
            children: [
              Text(
                l10n.liveBirds(s.live),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (s.ageWk case final age?) Text(l10n.ageWeeks(age)),
              Text(l10n.arrivedOn(dates.formatFullDate(s.cohort.arrivalDate))),
              if (!open) Text(l10n.cohortIsClosed),
            ],
          ),
          CohortCages(cohortId),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/cohorts/$cohortId/dashboard'),
            child: Text(l10n.dashboardOpen),
          ),
          if (open) ...[
            FilledButton(
              onPressed: () => context.push('/cohorts/$cohortId/day'),
              child: Text(l10n.dayEntry),
            ),
            OutlinedButton(
              onPressed: () => context.push('/cohorts/$cohortId/event'),
              child: Text(l10n.eventNew),
            ),
            OutlinedButton(
              onPressed: () => context.push('/cohorts/$cohortId/import'),
              child: Text(l10n.importHistory),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _close(context, ref, s.cohort.name),
              child: Text(l10n.cohortClose),
            ),
          ],
          CohortCases(cohortId, show: ShownCases.all),
          SectionTitle(l10n.eventLog),
          if (events.isEmpty)
            Text(l10n.eventLogEmpty)
          else
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final e in events.reversed)
                    ListTile(
                      title: Text(eventLabel(l10n, e.type)),
                      subtitle: Text(
                        [
                          dates.formatFullDate(e.date),
                          ..._details(l10n, e, names, cages),
                        ].join('\n'),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<String> _details(
    AppLocalizations l10n,
    FarmEvent e,
    Map<String, String> names,
    Map<String, String> cages,
  ) {
    final raw = e.detailsJson;
    if (raw == null) return const [];
    final d = jsonDecode(raw) as Map<String, dynamic>;
    // A move between kandang (D-2); 'to_cohort_id' is from older records.
    if (e.type == EventType.kandangMove) {
      return [
        l10n.eventMoveDetail(
          d['count'] as int,
          cages[d['from_cage_id']] ?? '-',
          cages[d['to_cage_id']] ?? '-',
        ),
        if (d['note'] case final String note) note,
      ];
    }
    return [
      if (d['count'] case final int n) l10n.birdCountValue(n),
      if (names[d['to_cohort_id']] case final name?) l10n.movedTo(name),
      if (names[d['from_cohort_id']] case final name?) l10n.movedFrom(name),
      if (d['note'] case final String note) note,
    ];
  }

  Future<void> _close(BuildContext context, WidgetRef ref, String name) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(recordControllerProvider);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cohortCloseTitle(name)),
        content: Text(l10n.cohortCloseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.cohortClose),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final saved = await trySave(
      context,
      () => controller.write((store) => store.closeCohort(cohortId)),
    );
    if (saved && context.mounted) context.pop();
  }
}
