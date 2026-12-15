// O-02 (D-4): the passages of the guides beside an answer, as reading matter
// and never as the app's advice.
import 'package:material_ui/material_ui.dart';

import '../../domain/retrieval/ranking.dart';
import '../../l10n/app_localizations.dart';

String _byline(AppLocalizations l10n, Passage p) => [
  // P-07: told apart from the shipped guides.
  if (p.store == KbStoreKind.user) l10n.libraryFromYours,
  ?p.publisher,
  ?p.year,
  if (p.heading.isNotEmpty) p.heading,
].join(' · ');

class SourceList extends StatelessWidget {
  const SourceList(this.passages, {super.key});

  final List<Passage> passages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (passages.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Text(l10n.chatSources, style: Theme.of(context).textTheme.titleSmall),
        for (final p in passages)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book),
            title: Text(p.title),
            subtitle: Text(_byline(l10n, p)),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) => _Quote(p),
            ),
          ),
      ],
    );
  }
}

/// A passage as its document has it.
class _Quote extends StatelessWidget {
  const _Quote(this.passage);

  final Passage passage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = passage;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatQuoteTitle, style: theme.textTheme.titleMedium),
          Text(l10n.chatQuoteNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Text(p.title, style: theme.textTheme.titleSmall),
          Text(_byline(l10n, p)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline, width: 4),
              ),
            ),
            child: SelectableText(p.text),
          ),
        ],
      ),
    );
  }
}
