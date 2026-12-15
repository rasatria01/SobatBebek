// P1 kelompok (D-3): every batch, where it lives and how it does.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/vet_card.dart';
import '../../app/widgets/ask_button.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_title.dart';
import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import '../cage/cage_view.dart';
import '../cage/unplaced_card.dart';
import '../cage/when_cages.dart';
import '../case/case_tile.dart';
import 'demo_banner.dart';
import 'first_run.dart';
import 'flock_row.dart';
import 'providers.dart';

class FlockListScreen extends ConsumerWidget {
  const FlockListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenCages(context, ref, (
    data,
    flags,
  ) {
    final l10n = AppLocalizations.of(context);
    bool isOpen(CageCohort c) => c.summary.cohort.closedAt == null;
    final open = data.cohorts.values.where(isOpen).toList();
    final closed = data.cohorts.values.where((c) => !isOpen(c)).toList();
    final views = cageViews(data, flags);
    return Scaffold(
      appBar: ScreenHeader(
        l10n.flocksTitle,
        subtitle: l10n.flocksSummary(
          open.length,
          open.fold(0, (sum, c) => sum + c.summary.live),
        ),
        actions: [
          IconButton(
            tooltip: l10n.cohortAdd,
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/new-cohort'),
          ),
        ],
      ),
      body: ScreenBody(
        children: [
          if (ref.watch(demoDataProvider).value ?? false) const DemoBanner(),
          if (flags.unreadable) VetCard([l10n.casesNotOpened]),
          if (open.isEmpty) const FirstRun(),
          for (final c in unplacedCohorts(data)) UnplacedCard(c),
          if (open.isNotEmpty) SectionTitle(l10n.flocksOpen),
          for (final c in open)
            FlockRow(
              c,
              cages: cageNamesOf(views, c.summary.cohort.id),
              sick: flags.covers(c.summary.cohort.id),
              casesSaid: flags.unreadable,
            ),
          if (closed.isNotEmpty) SectionTitle(l10n.cohortsClosed),
          for (final c in closed) ...[
            FlockRow(c, cages: const [], sick: false, closed: true),
            CohortCases(
              c.summary.cohort.id,
              show: ShownCases.vet,
              saidAbove: flags.unreadable,
            ),
          ],
        ],
      ),
      floatingActionButton: open.isEmpty ? null : const AskButton(),
    );
  });
}
