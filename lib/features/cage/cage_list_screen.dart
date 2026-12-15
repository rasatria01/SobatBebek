// P1 kandang (D-2): every kandang, the one that needs a look first.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import '../referral/referral_screen.dart' show VetCard;
import 'cage_sheet.dart';
import 'cage_tile.dart';
import 'cage_view.dart';
import 'providers.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cagesTitle),
        actions: [
          IconButton(
            tooltip: l10n.dashboardTitle,
            icon: const Icon(Icons.show_chart),
            onPressed: () => context.push('/dashboard'),
          ),
          IconButton(
            tooltip: l10n.cageAdd,
            icon: const Icon(Icons.add),
            onPressed: () => _add(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.cagesSummary(views.length, birds)),
          ),
          if (flags.unreadable)
            Padding(
              padding: const EdgeInsets.all(12),
              child: VetCard([l10n.casesNotOpened]),
            ),
          if (views.isNotEmpty) _StateCounts(views),
          for (final cohort in unplacedCohorts(data)) UnplacedCard(cohort),
          if (views.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.cagesEmpty, textAlign: TextAlign.center),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                l10n.cagesAll,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          for (final view in views) CageTile(view),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/chat'),
              icon: const Icon(Icons.chat),
              label: Text(l10n.cageAskAny),
            ),
          ),
        ],
      ),
    );
  }
}

/// How many kandang are in each state the design counts.
class _StateCounts extends StatelessWidget {
  const _StateCounts(this.views);

  final List<CageView> views;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          for (final (state, label) in [
            (CageState.turun, l10n.stateTurun),
            (CageState.waspada, l10n.stateWaspada),
            (CageState.normal, l10n.stateNormal),
            (CageState.empty, l10n.stateEmpty),
          ])
            Text('$label ${views.where((v) => v.state == state).length}'),
        ],
      ),
    );
  }
}
