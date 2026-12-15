// P-07 (T3-07, D-5) one document: its state, the parts held back by the safety
// scan (named, never shown), its name, the switch that takes it out of the
// search, and delete (soft). Its text is read as reading matter only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/section_title.dart';
import '../../data/database.dart';
import '../../data/kb/library_store.dart';
import '../../domain/kb/library.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'labels.dart';
import 'library_controller.dart';
import 'part_tile.dart';

class DocumentScreen extends ConsumerWidget {
  const DocumentScreen(this.id, {super.key});

  final String id;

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
      return _Detail(
        id: id,
        document: found.document,
        parts: found.parts,
        blocklist: list,
      );
    }),
  );
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({
    required this.id,
    required this.document,
    required this.parts,
    required this.blocklist,
  });

  final String id;
  final LibraryDocument document;
  final List<KbUserChunk> parts;
  final Blocklist blocklist;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  late final _name = TextEditingController(text: widget.document.source.title);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    final l10n = AppLocalizations.of(context);
    final params = await ref.read(libraryParamsProvider.future);
    if (!mounted) return;
    final fields = (title: _name.text, publisher: null, year: null);
    if (_name.text.trim().isEmpty) return _say(l10n.libraryNeedName);
    if (!fieldsFit(fields, params, widget.blocklist)) {
      return _say(l10n.libraryFieldRefused);
    }
    var done = true;
    final saved = await trySave(context, () async {
      done = await ref
          .read(libraryControllerProvider)
          .rename(widget.id, _name.text);
    });
    if (saved && !done && mounted) _say(l10n.libraryDeletedSource);
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(libraryControllerProvider);
    final name = shownText(
      widget.document.source.title,
      widget.blocklist,
      l10n,
    );
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.libraryDeleteTitle),
        content: Text(l10n.libraryDeleteBody(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.libraryDeleteConfirm),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final router = GoRouter.of(context);
    if (await trySave(context, () => controller.delete(widget.id))) {
      router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = widget.document;
    final source = d.source;
    final held = [
      for (final p in widget.parts)
        if (p.excludedFromAnswers) p,
    ];
    final readable = [
      for (final p in widget.parts)
        if (!p.excludedFromAnswers) p,
    ];
    final byline = [?source.publisher, ?source.year].join(' · ');
    final title = shownText(source.title, widget.blocklist, l10n);
    final head = <Widget>[
      StatePills(stateLabels(l10n, d)),
      SectionCard(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          Text(
            l10n.libraryDetailMeta(
              originLabel(l10n, source.origin),
              addedOn(context, source.createdAt),
            ),
          ),
          if (byline.isNotEmpty)
            Text(shownText(byline, widget.blocklist, l10n)),
          Text(l10n.libraryDetailParts(d.ready + d.excluded, d.ready)),
        ],
      ),
      if (held.isNotEmpty) ...[
        SectionTitle(l10n.libraryHeldTitle),
        Text(l10n.libraryHeldBody),
      ],
      for (final p in held)
        PartTile(
          number: p.ordinal,
          heading: p.heading,
          text: p.body,
          excluded: true,
          blocklist: widget.blocklist,
        ),
      const Divider(),
      SwitchListTile(
        title: Text(l10n.libraryEnabled),
        value: source.enabled,
        onChanged: (on) => trySave(
          context,
          () => ref.read(libraryControllerProvider).setEnabled(widget.id, on),
        ),
      ),
      TextField(
        controller: _name,
        decoration: InputDecoration(labelText: l10n.libraryFieldName),
      ),
      OutlinedButton(onPressed: _rename, child: Text(l10n.libraryRename)),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
          side: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        onPressed: _delete,
        child: Text(l10n.libraryDelete),
      ),
      if (readable.isNotEmpty) SectionTitle(l10n.libraryReadTitle),
    ];
    return Scaffold(
      appBar: ScreenHeader(title),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: head.length + readable.length,
        itemBuilder: (context, i) {
          if (i < head.length) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: head[i],
            );
          }
          final p = readable[i - head.length];
          return PartTile(
            number: p.ordinal,
            heading: p.heading,
            text: p.body,
            excluded: false,
            blocklist: widget.blocklist,
          );
        },
      ),
    );
  }
}
