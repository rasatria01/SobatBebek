// P-07 (D-5): "Tambah dokumen": pick a PDF, Word or text file, or paste text.
// A picked file is read on the phone here, before the import screen, so that a
// file that cannot be used is told so at once. Nothing is sent.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../l10n/app_localizations.dart';
import 'library_controller.dart';
import 'read_file.dart';
import 'sources.dart';

Future<void> showAddSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final params = await ref.read(libraryParamsProvider.future);
  if (!context.mounted) return;
  final choice = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.libraryAdd,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: Text(l10n.libraryPickFile),
              subtitle: Text(
                l10n.libraryPickFileHelp(params.maxFileBytes >> 20),
              ),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              leading: const Icon(Icons.content_paste),
              title: Text(l10n.libraryPaste),
              subtitle: Text(l10n.libraryPasteHelp),
              onTap: () => Navigator.pop(context, false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l10n.libraryPhotoLater,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (!choice) {
    await context.push('/library/add');
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  void say(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 8), content: Text(message)),
    );
  try {
    final picked = await ref.read(filePickerProvider)(params);
    if (picked == null) return;
    final content = await readPicked(
      picked,
      params,
      ref.read(pdfTextProvider),
      ref.read(offloadProvider),
    );
    await router.push('/library/add', extra: content);
  } on FileReadException catch (error) {
    say(switch (error.problem) {
      FileProblem.tooBig => l10n.libraryFileTooBig(params.maxFileBytes >> 20),
      FileProblem.unsupported => l10n.libraryFileUnsupported,
      FileProblem.locked => l10n.libraryPdfLocked,
      FileProblem.tooManyPages => l10n.libraryPdfTooLong(params.maxPages),
      FileProblem.tooMuchText => l10n.libraryTextTooLong,
      FileProblem.noText => l10n.libraryFileNoText,
      FileProblem.unreadable => l10n.libraryFileUnreadable,
    });
  } catch (error) {
    // The type only: a fault can quote the file.
    Logger().error('file not read: ${error.runtimeType}');
    say(l10n.libraryFileUnreadable);
  }
}
