// O-02 (D-4): the passages of the guides beside an answer, as reading matter
// and never as the app's advice.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/retrieval/ranking.dart';
import '../../l10n/app_localizations.dart';
import '../library/library_controller.dart';

String _byline(AppLocalizations l10n, Passage p) =>
    [?p.publisher, ?p.year, if (p.heading.isNotEmpty) p.heading].join(' · ');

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
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in passages)
              ActionChip(
                // Large enough to touch.
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(
                  p.store == KbStoreKind.starter
                      ? '${l10n.libraryBuiltinTag}: ${p.title}'
                      : p.title,
                ),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (context) => _Quote(p),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A passage as its document has it; of the farmer's own document, with a way
/// to its page unless it has since been deleted.
class _Quote extends ConsumerWidget {
  const _Quote(this.passage);

  final Passage passage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = passage;
    final own = p.store == KbStoreKind.user;
    final document = own ? ref.watch(documentProvider(p.sourceId)) : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(own ? l10n.libraryOwnTag : l10n.libraryBuiltinTag),
            ),
          ),
          Text(p.title, style: theme.textTheme.titleMedium),
          Text(_byline(l10n, p)),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline, width: 4),
              ),
            ),
            child: SelectableText(p.text),
          ),
          Text(l10n.chatQuoteNote, style: theme.textTheme.bodySmall),
          if (own)
            Text(l10n.libraryQuoteSent, style: theme.textTheme.bodySmall),
          if (own && document?.hasValue == true && document!.value == null)
            Text(l10n.libraryDeletedSource)
          else if (own)
            OutlinedButton(
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.pop(context);
                router.push('/library/${p.sourceId}');
              },
              child: Text(l10n.libraryOpen),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.libraryClose),
          ),
        ],
      ),
    );
  }
}
