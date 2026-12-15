// P-07 (D-5): the words of a document's kind and state on its row.
import 'package:material_ui/material_ui.dart';

import '../../data/kb/library_store.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';

String originLabel(AppLocalizations l10n, KbOrigin origin) => switch (origin) {
  KbOrigin.pdf => l10n.libraryTypePdf,
  KbOrigin.docx => l10n.libraryTypeDocx,
  KbOrigin.txt => l10n.libraryTypeTxt,
  KbOrigin.text => l10n.libraryTypeText,
  KbOrigin.photo => l10n.libraryTypePhoto,
};

String addedOn(BuildContext context, DateTime at) =>
    MaterialLocalizations.of(context).formatShortDate(at.toLocal());

/// The state chips of a document: held parts, switched off, or how far the
/// smart search has read it. Only some parts embedded means it is under way.
List<String> stateLabels(AppLocalizations l10n, LibraryDocument d) => [
  if (!d.source.enabled) l10n.libraryOff,
  if (d.excluded > 0) l10n.libraryHeld(d.excluded),
  if (d.source.enabled &&
      d.excluded == 0 &&
      d.embedded > 0 &&
      d.embedded < d.ready)
    l10n.libraryReading(d.embedded * 100 ~/ d.ready)
  else if (d.source.enabled && d.excluded == 0)
    l10n.libraryReady,
];

/// The state of a document as small pills.
class StatePills extends StatelessWidget {
  const StatePills(this.labels, {super.key});

  final List<String> labels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 4,
    children: [
      for (final label in labels)
        Chip(
          label: Text(label),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        ),
    ],
  );
}
