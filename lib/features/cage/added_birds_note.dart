// P1 R4 kandang (D-2): what adding birds to a batch means for its kandang. A
// full kandang is warned about, never refused.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';

class AddedBirdsNote extends ConsumerWidget {
  const AddedBirdsNote(this.cohortId, {super.key, required this.added});

  final String cohortId;

  /// Birds being added that are not counted yet.
  final int added;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(cageDataProvider).value;
    final cohort = data?.cohorts[cohortId];
    if (data == null || cohort == null || added <= 0) {
      return const SizedBox.shrink();
    }
    final stays = [
      for (final p in data.placements)
        if (p.cohortId == cohortId) p,
    ];
    if (stays.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final String text;
    if (stays.length > 1) {
      // No telling which kandang they are in.
      text = l10n.addedUnassigned;
    } else {
      final cage = data.everyCage[stays.single.cageId]!;
      final total = cohort.summary.live + added;
      if (overCapacity(
            capacity: cage.capacity,
            present: cohort.summary.live,
            incoming: added,
          ) ==
          0) {
        return const SizedBox.shrink();
      }
      text = l10n.addedOverCapacity(cage.name, cage.capacity!, total);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
      ),
    );
  }
}
