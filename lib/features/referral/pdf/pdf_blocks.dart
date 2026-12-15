// PDF blocks (T2-07 · O-04, T4-03 · O-03): the model both PDFs of the app are
// made of. Every string of a PDF is in its blocks, so that all of it can be
// scanned against the blocklist before anything is drawn.
import '../../../domain/orchestrator/planner.dart' show shownCohortName;
import '../../../domain/safety/blocklist.dart';

sealed class PdfBlock {
  const PdfBlock();

  /// Everything this block writes, one line each.
  Iterable<String> get lines;
}

class PdfHeading extends PdfBlock {
  const PdfHeading(this.text, {this.title = false});

  final String text;
  final bool title;

  @override
  Iterable<String> get lines => [text];
}

class PdfText extends PdfBlock {
  const PdfText(this.text);

  final String text;

  @override
  Iterable<String> get lines => [text];
}

class PdfBullets extends PdfBlock {
  const PdfBullets(this.items);

  final List<String> items;

  @override
  Iterable<String> get lines => items;
}

class PdfTable extends PdfBlock {
  const PdfTable(this.header, this.rows);

  final List<String> header;
  final List<List<String>> rows;

  @override
  Iterable<String> get lines => [
    for (final row in [header, ...rows]) row.join(' '),
  ];
}

/// One value a day; null is a gap, never 0 and never bridged.
class PdfChart extends PdfBlock {
  const PdfChart({
    required this.values,
    required this.maxY,
    required this.yLabels,
    required this.from,
    required this.to,
  });

  final List<double?> values;
  final double maxY;
  final List<String> yLabels; // top first
  final String from;
  final String to;

  @override
  Iterable<String> get lines => [...yLabels, from, to];
}

/// dd/mm/yyyy, as the farmer reads a date.
String pdfDate(DateTime d) =>
    '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';

/// A name the PDF may carry: it passes as in a warning and the built-in font,
/// which is Latin-1, can draw it. [blocklist] null passes none.
String? pdfName(String name, Blocklist? blocklist) =>
    name.trim().isNotEmpty &&
        name.runes.every(
          (r) => r >= 0x20 && r <= 0x7e || r >= 0xa0 && r <= 0xff,
        )
    ? shownCohortName(name, blocklist)
    : null;
