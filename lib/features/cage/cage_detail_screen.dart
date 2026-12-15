// P1 kandang (D-2): one kandang, what lives in it and how it got there.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../referral/referral_screen.dart' show VetCard;
import 'cage_view.dart';
import 'delete_cage.dart';
import 'detail_contents.dart';
import 'detail_empty.dart';
import 'detail_status.dart';
import 'history_section.dart';
import 'when_cages.dart';

class CageDetailScreen extends ConsumerWidget {
  const CageDetailScreen(this.cageId, {super.key});

  final String cageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenCages(context, ref, (data, flags) {
        final l10n = AppLocalizations.of(context);
        final view = cageViews(
          data,
          flags,
        ).where((v) => v.cage.id == cageId).firstOrNull;
        // Just deleted, and about to be left.
        if (view == null) return Scaffold(appBar: AppBar());
        final occupied = view.cohort != null;
        return Scaffold(
          appBar: AppBar(
            title: Text(view.cage.name),
            actions: [
              IconButton(
                tooltip: l10n.cageEdit,
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/kandang/$cageId/edit'),
              ),
              IconButton(
                tooltip: l10n.cageDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => deleteCage(context, ref, view),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (flags.unreadable) VetCard([l10n.casesNotOpened]),
              if (occupied) ...[
                CageStatus(view, today: data.today),
                CageContents(view),
              ] else
                CageEmpty(view, data),
              CageHistory(view, data),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.push('/chat'),
                icon: const Icon(Icons.chat),
                label: Text(occupied ? l10n.cageAsk : l10n.cageAskAny),
              ),
            ],
          ),
        );
      });
}
