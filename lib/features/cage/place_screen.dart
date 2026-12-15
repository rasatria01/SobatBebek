// P1 kandang (D-2): give a batch without a kandang one or several.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';
import 'labels.dart';
import 'place_form.dart';
import 'when_cages.dart';

/// A batch that is already stored.
class PlaceScreen extends ConsumerWidget {
  const PlaceScreen(this.cohortId, {super.key});

  final String cohortId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenCages(context, ref, (data, flags) {
        final l10n = AppLocalizations.of(context);
        final cohort = unplacedCohorts(data)
            .where((c) => c.summary.cohort.id == cohortId)
            .firstOrNull;
        // Placed already, closed or without birds: nothing to do here.
        if (cohort == null) return Scaffold(appBar: AppBar());
        final batch = cohort.summary.cohort;
        return PlaceForm(
          title: l10n.placeTitle,
          step: l10n.flockArrived(shortDate(context, batch.arrivalDate)),
          flock: batch.name,
          total: cohort.summary.live,
          arriving: false,
          date: data.today,
          cohortId: cohortId,
          sick: flags.covers(cohortId),
          data: data,
          flags: flags,
          save: (store, shares) => store.cages.place(
            cohortId,
            shares,
            date: store.today,
            sick: flags.of(cohortId),
          ),
          done: (router) => router.pop(),
        );
      });
}

/// Step 2 of a new batch: it is stored together with its kandang.
class PlaceNewScreen extends ConsumerWidget {
  const PlaceNewScreen(this.draft, {super.key});

  final NewCohort draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenCages(context, ref, (data, flags) {
        final l10n = AppLocalizations.of(context);
        return PlaceForm(
          title: l10n.splitTitle,
          step: l10n.splitStep,
          flock: draft.name,
          total: draft.startCount,
          arriving: true,
          date: draft.arrivalDate,
          sick: false,
          data: data,
          flags: flags,
          save: (store, shares) => store.cages.placeNew(draft, shares),
          done: (router) => router.go('/'),
        );
      });
}
