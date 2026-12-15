// P-07 (T3-07): a document the farmer adds on the phone: the limits of
// library_v*.json, the cleaning of text from a file or a photo, and its chunks
// as the safety scan leaves them (hard rule 3). Pure Dart.
import '../safety/blocklist.dart';
import 'chunker.dart';
import 'params.dart';

class LibraryParams {
  const LibraryParams({
    required this.version,
    required this.maxFileBytes,
    required this.maxPages,
    required this.maxTextRunes,
    required this.maxFieldRunes,
    required this.maxPhotos,
    required this.maxPhotoBytes,
    required this.maxPhotoPixels,
    required this.photoMaxSide,
    required this.photoJpegQuality,
    required this.pdfTimeoutSeconds,
    required this.minPageWords,
    required this.embedRequestsWarning,
    required this.embedRequestsPerRun,
  });

  factory LibraryParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'version': final int version,
          'max_file_bytes': {'v': final int file},
          'max_pages': {'v': final int pages},
          'max_text_runes': {'v': final int text},
          'max_field_runes': {'v': final int field},
          'max_photos': {'v': final int photos},
          'max_photo_bytes': {'v': final int photo},
          'max_photo_pixels': {'v': final int pixels},
          'photo_max_side': {'v': final int side},
          'photo_jpeg_quality': {'v': final int quality},
          'pdf_timeout_s': {'v': final int timeout},
          'min_page_words': {'v': final int words},
          'embed_requests_warning': {'v': final int warning},
          'embed_requests_per_run': {'v': final int perRun},
        }
        when [
              file,
              pages,
              text,
              field,
              photos,
              photo,
              pixels,
              side,
              quality,
              timeout,
              words,
              warning,
              perRun,
            ].every((n) => n >= 1) &&
            quality <= 100) {
      return LibraryParams(
        version: version,
        maxFileBytes: file,
        maxPages: pages,
        maxTextRunes: text,
        maxFieldRunes: field,
        maxPhotos: photos,
        maxPhotoBytes: photo,
        maxPhotoPixels: pixels,
        photoMaxSide: side,
        photoJpegQuality: quality,
        pdfTimeoutSeconds: timeout,
        minPageWords: words,
        embedRequestsWarning: warning,
        embedRequestsPerRun: perRun,
      );
    }
    throw const FormatException('library: parameters missing or out of range');
  }

  final int version;
  final int maxFileBytes;
  final int maxPages;
  final int maxTextRunes;
  final int maxFieldRunes;
  final int maxPhotos;
  final int maxPhotoBytes;

  /// A picture with more is not decoded.
  final int maxPhotoPixels;

  /// A photo is scaled down to this on its longer side before it is sent.
  final int photoMaxSide;
  final int photoJpegQuality;
  final int pdfTimeoutSeconds;

  /// A page with fewer words is taken to have no text layer.
  final int minPageWords;
  final int embedRequestsWarning;
  final int embedRequestsPerRun;
}

// pdfium writes a hyphen at a line end as one of these.
final _hyphenMark = RegExp('[\u0002\uFFFE]');
final _control = RegExp('[\u0000-\u0008\u000B-\u001F\u007F-\u009F\uFFFF]');

// Invisible characters, combining marks and variation selectors, private use
// (the bullets of symbol fonts) and the blank Braille cell.
final _unseen = RegExp(
  r'[\p{Cf}\p{Mn}\p{Me}\p{Co}\p{Cn}\u2800]',
  unicode: true,
);
final _softBreak = RegExp('\u00AD(?=[ \t]*\n)');

/// Text from a file, a photo or a paste, with plain line breaks and without
/// control or invisible characters, which could split a word the scan looks for.
/// A precomposed accented letter stays.
String cleanText(String text) => text
    .replaceAll('\r\n', '\n')
    .replaceAll('\r', '\n')
    .replaceAll(_hyphenMark, '-')
    .replaceAll(_softBreak, '-')
    .replaceAll(_control, '')
    .replaceAll(_unseen, '')
    .trim();

/// The numbers, from 1, of the [pages] without a usable text layer, as a
/// scanned page is.
List<int> textlessPages(List<String> pages, LibraryParams params) => [
  for (final (i, page) in pages.indexed)
    if (countWords(page) < params.minPageWords) i + 1,
];

/// What the farmer says about a document.
typedef SourceFields = ({String title, String? publisher, String? year});

/// Whether every field is short enough, the title is not empty and the scan
/// takes each: they are stored, shown and cited with the document.
bool fieldsFit(
  SourceFields fields,
  LibraryParams params,
  Blocklist blocklist,
) =>
    fields.title.trim().isNotEmpty &&
    [fields.title, fields.publisher, fields.year].every(
      (f) =>
          f == null ||
          f.runes.length <= params.maxFieldRunes &&
              !blocklist.refusesImported(f),
    );

/// A chunk to be stored; [excluded] chunks are never searched, embedded, sent
/// or shown.
typedef PlannedChunk = ({KbChunk chunk, bool excluded});

/// The chunks of [text], split and scanned as the shipped base is. A pair that a
/// blocked phrase runs across is excluded too, and a repeated chunk is left out.
List<PlannedChunk> planDocument(
  String text, {
  required String title,
  required KbParams kb,
  required Blocklist blocklist,
}) {
  final chunks = chunkDocument(
    cleanText(text),
    title: title,
    params: kb,
    blocklist: blocklist,
  );
  final excluded = [
    for (final c in chunks)
      c.excluded || [c.title, c.heading, c.text].any(blocklist.refusesImported),
  ];
  for (var i = 1; i < chunks.length; i++) {
    final first = chunks[i - 1], second = chunks[i];
    if (blockedAcrossChunks(
      (heading: first.heading, text: first.text),
      (heading: second.heading, text: second.text),
      blocklist,
    )) {
      excluded[i - 1] = excluded[i] = true;
    }
  }
  final hashes = <String>{};
  return [
    for (final (i, chunk) in chunks.indexed)
      if (hashes.add(chunk.hash)) (chunk: chunk, excluded: excluded[i]),
  ];
}

/// [items] in embedding requests, each within what a minute allows.
List<List<T>> embedBatches<T>(
  Iterable<T> items, {
  required int Function(T item) chars,
  required KbParams kb,
  required int maxTexts,
}) {
  final most = kb.embedTextsPerMinute < maxTexts
      ? kb.embedTextsPerMinute
      : maxTexts;
  final batches = <List<T>>[];
  var tokens = 0;
  for (final item in items) {
    final cost = chars(item) ~/ kb.charsPerToken + 1;
    if (batches.isEmpty ||
        batches.last.length >= most ||
        tokens + cost > kb.embedTokensPerMinute) {
      batches.add([]);
      tokens = 0;
    }
    batches.last.add(item);
    tokens += cost;
  }
  return batches;
}
