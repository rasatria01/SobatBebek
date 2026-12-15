// P-07 (T3-07): one part of a document, quoted as reading; a part the safety
// scan refuses is named, never shown (hard rule 3).
import 'package:material_ui/material_ui.dart';

import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';

/// A field of a stored document, if the scan lets it be shown.
String shownText(String text, Blocklist blocklist, AppLocalizations l10n) =>
    blocklist.refusesImported(text) ? l10n.libraryHidden : text;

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
            subtitle: Text(l10n.libraryHeldPart),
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
