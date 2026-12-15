// R4 referral summary and O-03 weekly report (T2-07 · O-04, T4-03): draws PDF
// blocks as a PDF, the one renderer of the app. It writes no text of its own. The built-in Helvetica is used, so nothing is
// downloaded; it draws Latin-1 only.
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'referral_document.dart';

const _small = pw.TextStyle(fontSize: 8);

/// [compress] false keeps the text readable in the bytes, for tests.
Future<Uint8List> referralPdf(ReferralDocument doc, {bool compress = true}) =>
    blocksPdf(doc.blocks, compress: compress);

/// The one renderer of the app's PDFs. [footer] goes at the foot of every page
/// with its number; it is scanned with the blocks by whoever passes it.
Future<Uint8List> blocksPdf(
  List<PdfBlock> blocks, {
  bool compress = true,
  String? footer,
}) {
  final pdf = pw.Document(compress: compress);
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      // A report of many kandang runs past the default of 20 pages.
      maxPages: 200,
      theme: pw.ThemeData.withFont().copyWith(
        defaultTextStyle: const pw.TextStyle(fontSize: 10),
      ),
      footer: footer == null
          ? null
          : (context) => pw.Padding(
              padding: const pw.EdgeInsets.only(top: 8),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(child: pw.Text(footer, style: _small)),
                  pw.SizedBox(width: 12),
                  pw.Text(
                    '${context.pageNumber}/${context.pagesCount}',
                    style: _small,
                  ),
                ],
              ),
            ),
      build: (context) => [for (final block in blocks) ..._draw(block)],
    ),
  );
  return pdf.save();
}

// A list, so that a long one can break over pages.
List<pw.Widget> _draw(PdfBlock block) => switch (block) {
  PdfHeading(:final text, :final title) => [
    // Not left alone at the foot of a page.
    if (!title) pw.NewPage(freeSpace: 80),
    pw.Padding(
      padding: pw.EdgeInsets.only(top: title ? 0 : 10, bottom: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: title ? 15 : 12,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
  ],
  PdfText(:final text) => [
    pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Text(text),
    ),
  ],
  PdfBullets(:final items) => [
    for (final item in items)
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: 3,
              height: 3,
              margin: const pw.EdgeInsets.only(top: 4, left: 2, right: 6),
              color: PdfColors.black,
            ),
            pw.Expanded(child: pw.Text(item)),
          ],
        ),
      ),
  ],
  PdfTable(:final header, :final rows) => [
    pw.TableHelper.fromTextArray(
      headers: header,
      data: rows,
      headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.all(3),
    ),
  ],
  final PdfChart chart => [_chart(chart)],
};

pw.Widget _chart(PdfChart chart) {
  const height = 130.0, axis = 36.0, inset = 4.0;
  return pw.Column(
    children: [
      pw.Row(
        children: [
          pw.SizedBox(
            width: axis,
            height: height,
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final label in chart.yLabels)
                  pw.Text(label, style: _small),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.SizedBox(
              height: height,
              // Inset by half a label, so that the lines meet their labels.
              child: pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: inset),
                child: pw.CustomPaint(
                  size: const PdfPoint(0, height - 2 * inset),
                  painter: (canvas, size) => _paint(canvas, size, chart),
                ),
              ),
            ),
          ),
        ],
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.only(left: axis, top: 2, bottom: 4),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(chart.from, style: _small),
            pw.Text(chart.to, style: _small),
          ],
        ),
      ),
    ],
  );
}

/// The runs of days with a value, as (day index, value). A day without one ends
/// a run, so that no line crosses it.
List<List<(int, double)>> chartRuns(List<double?> values) {
  final runs = <List<(int, double)>>[];
  var open = false;
  for (final (i, v) in values.indexed) {
    if (v != null) {
      if (!open) runs.add([]);
      runs.last.add((i, v));
    }
    open = v != null;
  }
  return runs;
}

// PDF coordinates start at the bottom.
void _paint(PdfGraphics canvas, PdfPoint size, PdfChart chart) {
  canvas
    ..setStrokeColor(PdfColors.grey400)
    ..setLineWidth(0.5);
  for (var i = 0; i <= 4; i++) {
    canvas.drawLine(0, size.y * i / 4, size.x, size.y * i / 4);
  }
  canvas
    ..strokePath()
    ..setStrokeColor(PdfColors.black)
    ..setFillColor(PdfColors.black)
    ..setLineWidth(1.2);
  final last = chart.values.length - 1;
  double x(int i) => last < 1 ? size.x / 2 : size.x * i / last;
  double y(double v) => size.y * v / chart.maxY;
  for (final run in chartRuns(chart.values)) {
    if (run.length > 1) {
      canvas.moveTo(x(run.first.$1), y(run.first.$2));
      for (final (i, v) in run.skip(1)) {
        canvas.lineTo(x(i), y(v));
      }
      canvas.strokePath();
    }
    for (final (i, v) in run) {
      canvas
        ..drawEllipse(x(i), y(v), 1.5, 1.5)
        ..fillPath();
    }
  }
}
