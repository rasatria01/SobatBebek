// O-02 (D-4): picks the kandang whose records go with the question. An empty
// one cannot be picked; one with a danger sign can, and then nothing is sent.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/orchestrator/planner.dart' show shownCohortNameOr;
import '../../l10n/app_localizations.dart';
import '../cage/cage_view.dart';
import '../cage/providers.dart';
import '../record/providers.dart';
import 'sheet_header.dart';

/// The id of the kandang picked; null if the sheet was closed.
Future<String?> showKandangSheet(BuildContext context) =>
    showChatSheet<String>(context, (context) => const _KandangSheet());

class _KandangSheet extends ConsumerWidget {
  const _KandangSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(cageDataProvider).value;
    final flags = ref.watch(vetFlagsProvider).value;
    final blocklist = ref.watch(blocklistProvider).value;
    String shown(String? name, String fallback) =>
        shownCohortNameOr(name, blocklist, fallback);
    final views = data == null || flags == null
        ? null
        : (cageViews(data, flags)
            ..sort((a, b) => a.cage.name.compareTo(b.cage.name)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(l10n.chatPickKandang),
        if (views == null)
          const LinearProgressIndicator()
        else if (views.isEmpty)
          ListTile(title: Text(l10n.chatNoKandang)),
        for (final view in views ?? const <CageView>[])
          ListTile(
            enabled: view.cohort != null,
            leading: Icon(
              view.sick ? Icons.warning_amber : Icons.home_outlined,
            ),
            title: Text(shown(view.cage.name, l10n.chatKandang)),
            subtitle: Text(switch (view.cohort) {
              null => l10n.chatKandangEmpty,
              final cohort when view.sick => l10n.chatKandangFlagged(
                shown(cohort.summary.cohort.name, l10n.caseCohortFallback),
              ),
              final cohort => l10n.chatKandangInfo(
                shown(cohort.summary.cohort.name, l10n.caseCohortFallback),
                view.birds,
              ),
            }),
            onTap: () => Navigator.of(context).pop(view.cage.id),
          ),
      ],
    );
  }
}
