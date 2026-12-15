// P1 kandang (D-2): deleting a kandang, which only an empty one allows.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'cage_view.dart';

/// Asks, then deletes and goes to the list. An occupied kandang offers the move
/// instead.
Future<void> deleteCage(
  BuildContext context,
  WidgetRef ref,
  CageView view,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = ref.read(recordControllerProvider);
  final router = GoRouter.of(context);
  final cohort = view.cohort;
  final full = cohort != null;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.delete_outline),
      title: Text(l10n.deleteCageTitle(view.cage.name)),
      content: Text(
        full
            ? l10n.deleteCageFull(view.birds, cohort.summary.cohort.name)
            : l10n.deleteCageEmpty,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            full
                ? l10n.closeDialog
                : MaterialLocalizations.of(context).cancelButtonLabel,
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(full ? l10n.cageMove : l10n.deleteAction),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;
  if (full) {
    router.push('/kandang/${view.cage.id}/move');
    return;
  }
  final deleted = await trySave(
    context,
    () => controller.write((store) => store.cages.delete(view.cage.id)),
  );
  if (deleted) router.go('/kandang');
}
