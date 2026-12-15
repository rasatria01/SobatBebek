// P-07 (T3-07) Pustaka: the farmer's documents, one of them with its parts, to
// switch off or delete. A part the safety scan refuses is named, never shown
// (hard rule 3).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/screen_header.dart';
import '../../data/kb/library_store.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'library_controller.dart';

/// A field of a stored document, if the scan lets it be shown.
String _shown(String text, Blocklist blocklist, AppLocalizations l10n) =>
    blocklist.refusesImported(text) ? l10n.libraryHidden : text;

String _counts(LibraryDocument d, AppLocalizations l10n) => [
  l10n.libraryParts(d.ready, d.excluded),
  if (!d.source.enabled) l10n.libraryOff,
].join(' · ');

/// One part of a document, quoted as reading; the text of a refused one is not
/// put on screen.
class PartTile extends StatelessWidget {
  const PartTile({
    super.key,
    required this.number,
    required this.heading,
    required this.text,
    required this.excluded,
    required this.blocklist,
  });

  final int number;
  final String heading;
  final String text;
  final bool excluded;
  final Blocklist blocklist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final headingRefused = blocklist.refusesImported(heading);
    // Scanned again: the list may be newer than the one the text passed.
    final refused =
        excluded || headingRefused || blocklist.refusesImported(text);
    final name = [
      l10n.libraryPart(number),
      if (heading.isNotEmpty && !headingRefused) heading,
    ].join(' · ');
    final part = refused
        ? ListTile(
            leading: Icon(Icons.block, color: theme.colorScheme.error),
            title: Text(name),
            subtitle: Text(l10n.libraryPartExcluded),
          )
        : ExpansionTile(
            leading: const Icon(Icons.menu_book),
            title: Text(name),
            shape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.chatQuoteNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              SelectableText(text),
            ],
          );
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      clipBehavior: Clip.antiAlias,
      child: part,
    );
  }
}

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(documentsProvider),
    (documents) => whenReady(context, ref.watch(blocklistProvider), (list) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        appBar: ScreenHeader(l10n.libraryTitle),
        body: ScreenBody(
          children: [
            SectionCard(children: [Text(l10n.libraryIntro)]),
            if (documents.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.libraryEmpty),
              ),
            for (final d in documents)
              ListRow(
                leading: Icons.description,
                title: _shown(d.source.title, list, l10n),
                subtitle: _counts(d, l10n),
                onTap: () => context.push('/library/${d.source.id}'),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(l10n.libraryAdd),
          onPressed: () => context.push('/library/add'),
        ),
      );
    }),
  );
}

class DocumentScreen extends ConsumerWidget {
  const DocumentScreen(this.id, {super.key});

  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(libraryControllerProvider);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.libraryDeleteTitle),
        content: Text(l10n.libraryDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.libraryDeleteConfirm),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final router = GoRouter.of(context);
    if (await trySave(context, () => controller.delete(id))) router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(documentProvider(id)),
    (found) => whenReady(context, ref.watch(blocklistProvider), (list) {
      final l10n = AppLocalizations.of(context);
      if (found == null) {
        return Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(l10n.libraryGone)),
        );
      }
      final (:document, :parts) = found;
      final source = document.source;
      final byline = [?source.publisher, ?source.year].join(' · ');
      return Scaffold(
        appBar: ScreenHeader(l10n.libraryTitle),
        body: ListView.builder(
          itemCount: parts.length + 1,
          itemBuilder: (context, i) {
            if (i > 0) {
              final part = parts[i - 1];
              return PartTile(
                number: part.ordinal,
                heading: part.heading,
                text: part.body,
                excluded: part.excludedFromAnswers,
                blocklist: list,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(_shown(source.title, list, l10n)),
                        subtitle: Text(
                          [
                            if (byline.isNotEmpty) _shown(byline, list, l10n),
                            _counts(document, l10n),
                          ].join('\n'),
                        ),
                      ),
                      SwitchListTile(
                        title: Text(l10n.libraryEnabled),
                        value: source.enabled,
                        onChanged: (on) => trySave(
                          context,
                          () => ref
                              .read(libraryControllerProvider)
                              .setEnabled(id, on),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete),
                        title: Text(l10n.libraryDelete),
                        onTap: () => _delete(context, ref),
                      ),
                    ],
                  ),
                ),
                if (document.excluded > 0)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.libraryExcludedNote),
                  ),
              ],
            );
          },
        ),
      );
    }),
  );
}
