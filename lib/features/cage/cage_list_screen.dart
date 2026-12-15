// P1 kandang (D-2): every kandang, the one that needs a look first.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/large_text.dart';
import '../../app/widgets/ask_button.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_title.dart';
import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_tile.dart';
import '../record/demo_banner.dart';
import '../record/first_run.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import '../../app/widgets/vet_card.dart';
import 'cage_sheet.dart';
import 'cage_tile.dart';
import 'cage_view.dart';
import 'providers.dart';
import 'state_counts.dart';
import 'unplaced_card.dart';
import 'when_cages.dart';

class CageListScreen extends ConsumerWidget {
  const CageListScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(recordControllerProvider);
    final fields = await askNewCage(context);
    if (fields == null || !context.mounted) return;
    await trySave(
      context,
      () => controller.write((store) => store.cages.add(fields)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenCages(
    context,
    ref,
    (data, flags) => _build(context, ref, data, flags),
  );

  Widget _build(
    BuildContext context,
    WidgetRef ref,
    CageData data,
    VetFlags flags,
  ) {
    final l10n = AppLocalizations.of(context);
    final views = cageViews(data, flags);
    // A batch in two kandang counts once.
    final birds = {for (final p in data.placements) p.cohortId}
        .fold(0, (sum, id) => sum + (data.cohorts[id]?.summary.live ?? 0));
    // Nothing recorded yet: the first steps instead of an empty list.
    final first = views.isEmpty && data.cohorts.isEmpty;
    // Vet cases of batches no kandang row can show.
    final placed = {for (final p in data.placements) p.cohortId};
    final summary = l10n.cagesSummary(views.length, birds);
    // A header line is cut off; the bird count must not be.
    final large = isLargeText(context);
    return Scaffold(
      appBar: ScreenHeader(
        l10n.cagesTitle,
        subtitle: large ? null : summary,
        actions: [
          IconButton(
            tooltip: l10n.dashboardTitle,
            icon: const Icon(Icons.show_chart),
            onPressed: () => context.push('/dashboard'),
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            tooltip: l10n.cageAdd,
            icon: const Icon(Icons.add),
            onPressed: () => _add(context, ref),
          ),
        ],
      ),
      body: ScreenBody(
        children: [
          if (large) Text(summary),
          if (ref.watch(demoDataProvider).value ?? false) const DemoBanner(),
          if (flags.unreadable) VetCard([l10n.casesNotOpened]),
          if (first)
            const FirstRun()
          else ...[
            if (views.isNotEmpty) StateCounts(views),
            for (final cohort in unplacedCohorts(data)) UnplacedCard(cohort),
            for (final c in data.cohorts.values)
              if (!placed.contains(c.summary.cohort.id))
                CohortCases(
                  c.summary.cohort.id,
                  show: ShownCases.vet,
                  saidAbove: flags.unreadable,
                  batch: c.summary.cohort.name,
                ),
            if (views.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.cagesEmpty, textAlign: TextAlign.center),
              )
            else
              SectionTitle(l10n.cagesAll),
            for (final view in views) CageTile(view),
          ],
        ],
      ),
      floatingActionButton: first ? null : const AskButton(),
    );
  }
}
