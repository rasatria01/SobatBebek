// P-07 (D-5): what a picked PDF, Word or text file gives: its text, read on the
// phone. Nothing of the file is logged and nothing is sent anywhere.
import '../../domain/kb/file_text.dart';
import '../../domain/kb/library.dart';
import '../../domain/record_types.dart';
import 'sources.dart';

enum FileProblem {
  tooBig,
  unsupported,
  locked,
  unreadable,
  tooManyPages,
  tooMuchText,
  noText,
}

class FileReadException implements Exception {
  const FileReadException(this.problem);

  final FileProblem problem;

  @override
  String toString() => 'FileReadException(${problem.name})';
}

/// A file read. [pages] is stated only by a PDF; [skipped] are the pages of a
/// PDF with no text layer.
typedef FileContent = ({
  String name,
  KbOrigin origin,
  String text,
  int bytes,
  int? pages,
  List<int> skipped,
});

/// The name without its extension.
String titleOf(String file) {
  final dot = file.lastIndexOf('.');
  return dot > 0 ? file.substring(0, dot) : file;
}

/// Throws [FileReadException].
Future<FileContent> readPicked(
  PickedFile picked,
  LibraryParams params,
  PdfTextReader pdf,
  Offload offload,
) async {
  final bytes = picked.bytes;
  if (bytes == null) throw const FileReadException(FileProblem.tooBig);
  final extension = picked.name.split('.').last.toLowerCase();
  final name = titleOf(picked.name);
  FileContent done(
    KbOrigin origin,
    String text, {
    int? pages,
    skipped = const <int>[],
  }) {
    if (text.trim().isEmpty) throw const FileReadException(FileProblem.noText);
    return (
      name: name,
      origin: origin,
      text: text,
      bytes: bytes.length,
      pages: pages,
      skipped: skipped,
    );
  }

  try {
    switch (extension) {
      case 'pdf':
        final pages = await pdf(bytes, params);
        final skipped = textlessPages(pages, params);
        if (skipped.length == pages.length) {
          throw const FileReadException(FileProblem.noText);
        }
        return done(
          KbOrigin.pdf,
          pages.join('\n\n'),
          pages: pages.length,
          skipped: skipped,
        );
      case 'docx':
        final max = params.maxTextRunes;
        return done(
          KbOrigin.docx,
          await offload(() => docxText(bytes, maxRunes: max)),
        );
      case 'txt':
        return done(KbOrigin.txt, await offload(() => txtText(bytes)));
    }
  } on PdfReadException catch (error) {
    throw FileReadException(switch (error.problem) {
      PdfProblem.locked => FileProblem.locked,
      PdfProblem.unreadable => FileProblem.unreadable,
      PdfProblem.tooManyPages => FileProblem.tooManyPages,
      PdfProblem.tooMuchText => FileProblem.tooMuchText,
    });
  } on FileTextException catch (error) {
    throw FileReadException(
      error.problem == FileTextProblem.tooMuchText
          ? FileProblem.tooMuchText
          : FileProblem.unreadable,
    );
  }
  throw const FileReadException(FileProblem.unsupported);
}
