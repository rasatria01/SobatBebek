// P-07 (T3-07) adding a document: describe it, take its text from a PDF, a paste
// or photos, check the parts and save. Photos go to Google only after the farmer
// confirms it. What a photo is read as is untrusted: it only becomes document
// text, which the farmer sees, and may correct, before saving; text with a part
// the safety scan refuses is not put into the field.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../domain/kb/library.dart';
import '../../domain/kb/params.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/llm_provider.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'library_controller.dart';
import 'library_screen.dart';
import 'sources.dart';

typedef _Setup = ({LibraryParams params, KbParams kb, Blocklist blocklist});

final _setupProvider = FutureProvider.autoDispose<_Setup>((ref) async {
  final params = ref.watch(libraryParamsProvider.future);
  final kb = ref.watch(kbParamsProvider.future);
  final blocklist = ref.watch(blocklistProvider.future);
  return (params: await params, kb: await kb, blocklist: await blocklist);
});

class AddDocumentScreen extends ConsumerWidget {
  const AddDocumentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenReady(context, ref.watch(_setupProvider), _AddDocument.new);
}

class _AddDocument extends ConsumerStatefulWidget {
  const _AddDocument(this.setup);

  final _Setup setup;

  @override
  ConsumerState<_AddDocument> createState() => _AddDocumentState();
}

class _AddDocumentState extends ConsumerState<_AddDocument> {
  final _title = TextEditingController();
  final _publisher = TextEditingController();
  final _year = TextEditingController();
  final _text = TextEditingController();

  /// Text that is not put into the field: a PDF's, or a photo's that holds a
  /// refused part. The field is hidden meanwhile; what was typed in it is kept
  /// and saved too.
  String? _held;
  KbOrigin _origin = KbOrigin.text;
  List<Photo> _photos = const [];

  /// What is said about the PDF or the photos.
  List<String> _notes = const [];

  /// Not null on the check before saving.
  List<PlannedChunk>? _plan;
  bool _busy = false;

  /// A PDF or the photos are being read; not so while the farmer is asked.
  bool _reading = false;

  /// Set from the first tap on save, so that it is saved and left only once.
  bool _saving = false;

  /// The farmer has chosen to leave; no further photo is sent.
  bool _left = false;

  @override
  void dispose() {
    _title.dispose();
    _publisher.dispose();
    _year.dispose();
    _text.dispose();
    super.dispose();
  }

  bool get _started =>
      _held != null ||
      _photos.isNotEmpty ||
      [_title, _publisher, _year, _text].any((c) => c.text.isNotEmpty);

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 8), content: Text(message)),
    );

  /// Runs [work] with the buttons off. A fault is logged by its type only, as it
  /// can quote the document.
  Future<void> _run(Future<void> Function() work, String failed) async {
    // An earlier message would lie over the buttons.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _busy = true);
    try {
      await work();
    } catch (error) {
      Logger().error('document not added: ${error.runtimeType}');
      if (mounted) _say(failed);
    } finally {
      if (mounted) setState(() => _busy = _reading = false);
    }
  }

  /// Drops the photos not read yet; without any, the text held.
  void _clear() => setState(() {
    if (_photos.isNotEmpty) {
      _photos = const [];
      return;
    }
    _held = null;
    _notes = const [];
    if (_text.text.trim().isEmpty) _origin = KbOrigin.text;
  });

  static String _join(String? first, String second) =>
      first == null || first.trim().isEmpty
      ? second
      : '${first.trim()}\n\n$second';

  Future<void> _pickPdf() {
    final l10n = AppLocalizations.of(context);
    final params = widget.setup.params;
    return _run(() async {
      final picked = await ref.read(pdfPickerProvider)(params);
      if (picked == null || !mounted) return;
      final bytes = picked.bytes;
      if (bytes == null) {
        return _say(l10n.libraryFileTooBig(params.maxPdfBytes >> 20));
      }
      setState(() => _reading = true);
      final List<String> pages;
      try {
        pages = await ref.read(pdfTextProvider)(bytes, params);
      } on PdfReadException catch (error) {
        if (!mounted) return;
        return _say(switch (error.problem) {
          PdfProblem.locked => l10n.libraryPdfLocked,
          PdfProblem.unreadable => l10n.libraryPdfUnreadable,
          PdfProblem.tooManyPages => l10n.libraryPdfTooLong(params.maxPages),
          PdfProblem.tooMuchText => l10n.libraryTextTooLong,
        });
      }
      if (!mounted) return;
      final textless = textlessPages(pages, params);
      if (textless.length == pages.length) {
        setState(() => _notes = [l10n.libraryPdfScanned]);
        return;
      }
      setState(() {
        _held = _join(_held, pages.join('\n\n'));
        // Text read by the model stays marked as such.
        if (_origin != KbOrigin.photo) _origin = KbOrigin.pdf;
        _notes = [
          l10n.libraryPdfRead(pages.length),
          if (textless.isNotEmpty)
            l10n.libraryPdfSkipped(textless.length, textless.join(', ')),
        ];
        final name = picked.name.replaceFirst(
          RegExp(r'\.pdf$', caseSensitive: false),
          '',
        );
        final fields = (title: name, publisher: null, year: null);
        if (_title.text.isEmpty &&
            fieldsFit(fields, params, widget.setup.blocklist)) {
          _title.text = name;
        }
      });
    }, l10n.libraryPdfUnreadable);
  }

  Future<void> _pickPhotos() {
    final l10n = AppLocalizations.of(context);
    final params = widget.setup.params;
    return _run(() async {
      final picked = await ref.read(photoPickerProvider)(params);
      if (picked == null || !mounted) return;
      if (picked.problem case final problem?) {
        return _say(switch (problem) {
          PhotoProblem.tooMany => l10n.libraryPhotosTooMany(params.maxPhotos),
          PhotoProblem.tooBig => l10n.libraryPhotoTooBig(
            params.maxPhotoBytes >> 20,
          ),
          PhotoProblem.notImage => l10n.libraryPhotoNotImage,
        });
      }
      setState(() => _photos = picked.photos);
    }, l10n.libraryPhotoNotImage);
  }

  String _why(LlmFailure failure, AppLocalizations l10n) => switch (failure) {
    LlmFailure.noKey => l10n.libraryOcrNoKey,
    LlmFailure.keyRejected => l10n.libraryOcrKeyRejected,
    LlmFailure.quota => l10n.libraryOcrQuota,
    LlmFailure.network || LlmFailure.server => l10n.libraryOcrOffline,
    _ => l10n.libraryOcrFailed,
  };

  /// Asks, and only then sends the photos.
  Future<void> _readPhotos() {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(libraryControllerProvider);
    final photos = _photos;
    return _run(() async {
      final cannot = await controller.cannotRead();
      if (!mounted) return;
      if (cannot != null) return _say(_why(cannot, l10n));
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(l10n.libraryOcrTitle),
          content: Text(l10n.libraryOcrBody(photos.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.libraryOcrSend),
            ),
          ],
        ),
      );
      if (agreed != true || !mounted) return;
      setState(() => _reading = true);
      final read = await controller.readPhotos(
        photos,
        cancelled: () => !mounted || _left,
      );
      if (!mounted) return;
      final failure = read.failure;
      final text = read.pages.where((p) => p.isNotEmpty).join('\n\n');
      if (text.isEmpty) {
        return _say(
          failure == null ? l10n.libraryOcrEmpty : _why(failure, l10n),
        );
      }
      final refused = widget.setup.blocklist.refusesImported(text);
      final held = refused || _held != null;
      setState(() {
        _origin = KbOrigin.photo;
        _photos = const [];
        if (held) {
          _held = _join(_held, text);
        } else {
          _text.text = _join(_text.text, text);
        }
        _notes = [
          if (failure != null)
            l10n.libraryOcrPartial(
              read.pages.length,
              photos.length,
              _why(failure, l10n),
            ),
          refused
              ? l10n.libraryOcrWithheld
              : held
              ? l10n.libraryOcrAdded
              : l10n.libraryOcrReview,
        ];
      });
    }, l10n.libraryOcrFailed);
  }

  SourceFields get _fields {
    String? given(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    return (
      title: _title.text.trim(),
      publisher: given(_publisher),
      year: given(_year),
    );
  }

  void _check() {
    final l10n = AppLocalizations.of(context);
    final (:params, :kb, :blocklist) = widget.setup;
    final fields = _fields;
    if (fields.title.isEmpty) return _say(l10n.libraryNeedTitle);
    if (!fieldsFit(fields, params, blocklist)) {
      return _say(l10n.libraryFieldRefused);
    }
    if (_photos.isNotEmpty) return _say(l10n.libraryUnreadPhotos);
    final held = _held;
    final text = held == null ? _text.text : _join(_text.text, held);
    if (text.runes.length > params.maxTextRunes) {
      return _say(l10n.libraryTextTooLong);
    }
    final plan = planDocument(
      text,
      title: fields.title,
      kb: kb,
      blocklist: blocklist,
    );
    if (plan.isEmpty) return _say(l10n.libraryNeedText);
    FocusScope.of(context).unfocus();
    setState(() => _plan = plan);
  }

  Future<void> _save(List<PlannedChunk> plan) async {
    if (_saving) return;
    _saving = true;
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(libraryControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    await _run(() async {
      try {
        await controller.add(_fields, _origin, plan);
      } catch (_) {
        _saving = false;
        rethrow;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.librarySaved(plan.where((p) => !p.excluded).length),
          ),
        ),
      );
      router.pop();
    }, l10n.saveFailed);
  }

  /// A field; [long] is the one for the document's own text.
  Widget _field(
    TextEditingController controller,
    String label, {
    String? help,
    bool long = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      minLines: long ? 5 : 1,
      maxLines: long ? 12 : 1,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        helperText: help,
        helperMaxLines: 3,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Widget _edit(AppLocalizations l10n) => FormScaffold(
    title: l10n.libraryAdd,
    buttonLabel: l10n.libraryCheck,
    onPressed: _busy ? null : _check,
    children: [
      _field(_title, l10n.libraryFieldTitle),
      _field(
        _publisher,
        l10n.libraryFieldPublisher,
        help: l10n.libraryOptional,
      ),
      _field(_year, l10n.libraryFieldYear, help: l10n.libraryOptional),
      OutlinedButton.icon(
        icon: const Icon(Icons.picture_as_pdf),
        label: Text(l10n.libraryPickPdf),
        onPressed: _busy ? null : _pickPdf,
      ),
      OutlinedButton.icon(
        icon: const Icon(Icons.photo),
        label: Text(l10n.libraryPickPhotos),
        onPressed: _busy ? null : _pickPhotos,
      ),
      if (_reading) const LinearProgressIndicator(),
      for (final note in _notes)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(note),
        ),
      if (_photos.isNotEmpty) ...[
        Text(l10n.libraryPhotos(_photos.length)),
        FilledButton.tonal(
          onPressed: _busy ? null : _readPhotos,
          child: Text(l10n.libraryReadPhotos),
        ),
      ],
      if (_held != null || _photos.isNotEmpty)
        TextButton(
          onPressed: _busy ? null : _clear,
          child: Text(l10n.libraryClear),
        ),
      const SizedBox(height: 12),
      if (_held == null)
        _field(
          _text,
          l10n.libraryTextField,
          help: l10n.libraryTextHelp,
          long: true,
        )
      else if (_text.text.trim().isNotEmpty)
        Text(l10n.libraryTypedKept),
    ],
  );

  Widget _preview(AppLocalizations l10n, List<PlannedChunk> plan) {
    final (:params, :kb, :blocklist) = widget.setup;
    final ready = [
      for (final p in plan)
        if (!p.excluded) p.chunk,
    ];
    final requests = embedBatches(
      ready,
      chars: (c) => c.text.length + _fields.title.length,
      kb: kb,
      maxTexts: maxEmbedTexts,
    ).length;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryPreviewTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: plan.length + 1,
                itemBuilder: (context, i) {
                  if (i > 0) {
                    final (:chunk, :excluded) = plan[i - 1];
                    return PartTile(
                      number: i,
                      heading: chunk.heading,
                      text: chunk.text,
                      excluded: excluded,
                      blocklist: blocklist,
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Text(
                          _fields.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          l10n.libraryParts(
                            ready.length,
                            plan.length - ready.length,
                          ),
                        ),
                        if (ready.length < plan.length)
                          Text(l10n.libraryExcludedNote),
                        Text(l10n.libraryEmbedNote),
                        if (requests > params.embedRequestsWarning)
                          Text(l10n.libraryBigWarning(requests)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: _busy || _saving
                        ? null
                        : () => setState(() => _plan = null),
                    child: Text(l10n.libraryBack),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy || _saving ? null : () => _save(plan),
                      child: Text(l10n.librarySave),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = _plan;
    return PopScope(
      canPop: plan == null && !_started,
      onPopInvokedWithResult: (didPop, _) async {
        // The screen leaves by itself once the save is done.
        if (didPop || _saving) return;
        if (_plan != null) {
          setState(() => _plan = null);
        } else if (await confirmDiscard(context) && context.mounted) {
          _left = true;
          Navigator.pop(context);
        }
      },
      child: plan == null ? _edit(l10n) : _preview(l10n, plan),
    );
  }
}
