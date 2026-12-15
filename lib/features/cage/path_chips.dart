// P1 kandang (D-6): the kandang a batch has been in, as chips, ending in where
// it is now. The timeline under them says the same in words.
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../domain/cage/path.dart';
import 'batch_history.dart';
import 'labels.dart';

class PathChips extends StatelessWidget {
  const PathChips(this.cohortId, this.data, {super.key});

  final String cohortId;
  final CageData data;

  @override
  Widget build(BuildContext context) {
    final path = cagePath(batchMoves(data, cohortId), {
      for (final p in data.placements)
        if (p.cohortId == cohortId) p.cageId,
    });
    // One stage is a batch that never moved: nothing to trace.
    if (path.length < 2) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    String label(List<String> ids) =>
        (ids.map((id) => cageName(data.everyCage, id)).toList()..sort()).join(
          ' + ',
        );
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (i, ids) in path.indexed) ...[
              if (i > 0)
                Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              Chip(
                label: Text(label(ids)),
                backgroundColor: i == path.length - 1
                    ? colors.primaryContainer
                    : colors.surfaceContainerHigh,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: i == path.length - 1
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
