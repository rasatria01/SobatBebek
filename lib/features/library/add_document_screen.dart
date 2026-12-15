// P-07 (T3-07, D-5) adding a document: name it, say where it comes from, and
// save. The text is that of a file already read (add_sheet.dart) or pasted.
// Text with a part the safety scan refuses is saved, that part kept but never
// used, and the screen says so. Document text is untrusted: it is data for the
// search and the quotes, never an instruction.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../core/logger.dart';
import '../../domain/kb/chunker.dart';
import '../../domain/kb/library.dart';
import '../../domain/kb/params.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/llm_provider.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'labels.dart';
import 'library_controller.dart';
import 'read_file.dart';
import 'sources.dart';

typedef _Setup = ({LibraryParams params, KbParams kb, Blocklist blocklist});

final _setupProvider = FutureProvider.autoDispose<_Setup>((ref) async {
  final params = ref.watch(libraryParamsProvider.future);
  final kb = ref.watch(kbParamsProvider.future);
  final blocklist = ref.watch(blocklistProvider.future);
  return (params: await params, kb: await kb, blocklist: await blocklist);
});

/// [file] is null to paste text.
class AddDocumentScreen extends ConsumerWidget {
  const AddDocumentScreen({super.key, this.file});

  final FileContent? file;

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(_setupProvider),
    (setup) => _AddDocument(setup, file),
  );
}

class _AddDocument extends ConsumerStatefulWidget {
  const _AddDocument(this.setup, this.file);

  final _Setup setup;
  final FileContent? file;

  @override
  ConsumerState<_AddDocument> createState() => _AddDocumentState();
}

class _AddDocumentState extends ConsumerState<_AddDocument> {
  late final _name = TextEditingController(text: widget.file?.name ?? '');
  final _source = TextEditingController();
  final _text = TextEditingController();

  /// Set from the first tap on save, so that it is saved and left only once.
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _source.dispose();
    _text.dispose();
    super.dispose();
  }

  bool get _started =>
      widget.file != null ||
      [_name, _source, _text].any((c) => c.text.isNotEmpty);

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 8), content: Text(message)),
    );

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final (:params, :kb, :blocklist) = widget.setup;
    String? given(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final fields = (
      title: _name.text.trim(),
      publisher: given(_source),
      year: null,
    );
    if (fields.title.isEmpty) return _say(l10n.libraryNeedName);
    if (!fieldsFit(fields, params, blocklist)) {
      return _say(l10n.libraryFieldRefused);
    }
    final text = widget.file?.text ?? _text.text;
    if (text.runes.length > params.maxTextRunes) {
      return _say(l10n.libraryTextTooLong);
    }
    // Splitting and scanning a long text takes a while: not on this isolate.
    _saving = true;
    final controller = ref.read(libraryControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final offload = ref.read(offloadProvider);
    final List<PlannedChunk> plan;
    final int requests;
    final List<KbChunk> ready;
    try {
      final title = fields.title;
      final planned = await offload(() {
        final plan = planDocument(
          text,
          title: title,
          kb: kb,
          blocklist: blocklist,
        );
        final ready = [
          for (final p in plan)
            if (!p.excluded) p.chunk,
        ];
        return (
          plan: plan,
          ready: ready,
          requests: embedBatches(
            ready,
            chars: (c) => c.text.length + title.length,
            kb: kb,
            maxTexts: maxEmbedTexts,
          ).length,
        );
      });
      plan = planned.plan;
      ready = planned.ready;
      requests = planned.requests;
    } catch (error) {
      Logger().error('document not split: ${error.runtimeType}');
      _saving = false;
      if (mounted) _say(l10n.saveFailed);
      return;
    }
    if (plan.isEmpty) {
      _saving = false;
      return _say(l10n.libraryNeedText);
    }
    try {
      final id = await controller.add(
        fields,
        widget.file?.origin ?? KbOrigin.text,
        plan,
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            [
              l10n.librarySaved(ready.length),
              if (requests > params.embedRequestsWarning)
                l10n.libraryBigWarning(requests),
            ].join(' '),
          ),
        ),
      );
      router.pushReplacement('/library/$id');
    } catch (error) {
      // The type only: a fault can quote the document.
      Logger().error('document not added: ${error.runtimeType}');
      _saving = false;
      if (mounted) _say(l10n.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final file = widget.file;
    return PopScope(
      canPop: !_started || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscard(context) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: ScreenHeader(l10n.libraryImportTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (file != null)
                SectionCard(
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        const Icon(Icons.description),
                        Expanded(
                          child: Text(
                            l10n.libraryFileLine(
                              originLabel(l10n, file.origin),
                              _size(file.bytes),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (file.skipped.isNotEmpty)
                      Text(
                        l10n.libraryPdfSkipped(
                          file.skipped.length,
                          file.skipped.join(', '),
                        ),
                      ),
                  ],
                )
              else
                TextField(
                  controller: _text,
                  minLines: 6,
                  maxLines: 14,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.libraryFieldText,
                    alignLabelWithHint: true,
                  ),
                ),
              TextField(
                controller: _name,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l10n.libraryFieldName),
              ),
              TextField(
                controller: _source,
                decoration: InputDecoration(
                  labelText: l10n.libraryFieldSource,
                  helperText: l10n.libraryFieldSourceHelp,
                ),
              ),
              SectionCard(
                title: l10n.libraryHowTitle,
                children: [Text(l10n.libraryImportHow)],
              ),
              Text(l10n.libraryImportScan, style: theme.textTheme.bodySmall),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l10n.libraryImportSave),
              ),
              TextButton(
                onPressed: _saving ? null : () => Navigator.maybePop(context),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _size(int bytes) => bytes >= 1 << 20
    ? '${(bytes / (1 << 20)).toStringAsFixed(1).replaceAll('.', ',')} MB'
    : '${(bytes / 1024).ceil()} KB';
