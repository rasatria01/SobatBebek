// O-03 weekly report (T4-03): what goes into the PDF. Every string of it is in
// this model, so that all of it is scanned against the blocklist before it is
// drawn. Only the app's own wording, figures of the records and filtered
// names and notes go in; nothing is advice and nothing comes from a model.
// Missing data is written "belum dicatat", never 0. Offline.
import '../../domain/record_types.dart';
import '../../domain/report/weekly_report.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../cage/status_advice_line.dart' show statusAdviceText;
import '../dashboard/trend_chart.dart' show decimal;
import '../referral/pdf/pdf_blocks.dart';

// Layout, not parameters: a note longer than this is cut, because one block of
// text cannot break over a page.
const _noteLength = 300;

class ReportDocument {
  const ReportDocument(this.blocks, {required this.footer});

  final List<PdfBlock> blocks;

  /// At the foot of every page.
  final String footer;

  String get text => [for (final b in blocks) ...b.lines, footer].join('\n');
}

/// The report may not be made: its text matches the blocklist.
class ReportTextBlocked implements Exception {
  const ReportTextBlocked();

  @override
  String toString() => 'ReportTextBlocked';
}

/// 1234567 as 1.234.567.
String groupedInt(int n) =>
    '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

/// The text of a note as the PDF may draw it: the built-in font is Latin-1, so
/// other characters are left out, and it is cut at [_noteLength]. Null when
/// nothing is left.
String? pdfNote(String note) {
  final kept = String.fromCharCodes(
    note.runes.map(
      (r) => r < 0x20 || r > 0x7e && r < 0xa0 || r > 0xff ? 0x20 : r,
    ),
  ).replaceAll(RegExp(r'\s+'), ' ').trim();
  if (kept.isEmpty) return null;
  return kept.length > _noteLength ? kept.substring(0, _noteLength) : kept;
}

/// [report] as blocks, with all its text passed by [blocklist]. Names and
/// notes that do not pass are left out. Throws [ReportTextBlocked].
ReportDocument weeklyReportDocument(
  WeeklyReport report, {
  required String farmName,
  required AppLocalizations l10n,
  required Blocklist blocklist,
}) {
  // A name may also match only next to what stands around it.
  for (final names in [blocklist, null]) {
    final doc = _write(report, farmName, l10n, blocklist, names);
    if (!blocklist.isBlocked(doc.text)) return doc;
  }
  throw const ReportTextBlocked();
}

ReportDocument _write(
  WeeklyReport report,
  String farmName,
  AppLocalizations l10n,
  Blocklist blocklist,
  Blocklist? names,
) {
  String count(int? n) => n == null ? l10n.reportNotRecorded : groupedInt(n);
  String pct(double? v) =>
      v == null ? l10n.reportNotRecorded : l10n.percent(decimal(v));
  String name(String raw) => pdfName(raw, names) ?? l10n.pdfNameOmitted;
  String named(CohortWeek c) => switch (c.closedOn) {
    final closed? => l10n.reportClosedOn(name(c.name), pdfDate(closed)),
    null => name(c.name),
  };
  String status(CohortStatus s) => switch (s) {
    CohortStatus.turun => l10n.stateTurun,
    CohortStatus.waspada => l10n.stateWaspada,
    CohortStatus.normal => l10n.stateNormal,
  };

  final farm = pdfName(farmName, names);
  final blocks = <PdfBlock>[
    PdfHeading(l10n.reportTitle, title: true),
    if (farm != null) PdfText(l10n.reportFarm(farm)),
    PdfText(l10n.reportWeek(pdfDate(report.from), pdfDate(report.to))),
    PdfText(l10n.reportIntro),
  ];

  if (report.isEmpty) {
    blocks.add(PdfText(l10n.reportEmpty));
  } else {
    blocks
      ..add(PdfHeading(l10n.reportOverview))
      ..add(
        PdfTable(
          [
            l10n.reportColGroup,
            l10n.reportColStart,
            l10n.reportColEnd,
            l10n.reportColDeaths,
            l10n.reportColEggs,
            l10n.reportColHdp,
            l10n.reportColPrev,
          ],
          [
            for (final c in report.cohorts)
              [
                named(c),
                count(c.birdsStart),
                count(c.birdsEnd),
                count(c.deaths),
                count(c.eggs),
                pct(c.hdp7),
                pct(c.hdp7Before),
              ],
            [
              l10n.reportTotal,
              count(report.birdsStart),
              count(report.birdsEnd),
              count(report.deaths),
              count(report.eggs),
              pct(report.hdp7),
              pct(report.hdp7Before),
            ],
          ],
        ),
      );
    if (report.partial) blocks.add(PdfText(l10n.reportPartial));

    for (final c in report.cohorts) {
      final notes = <String>[];
      var omitted = 0;
      for (final (:date, :text) in c.notes) {
        final note = pdfNote(text);
        // As it is drawn: a unit may be blocked only after a number.
        final line = note == null
            ? null
            : l10n.reportNoteLine(pdfDate(date), note);
        if (line != null &&
            !blocklist.isBlocked(note!) &&
            !blocklist.isBlocked(line)) {
          notes.add(line);
        } else {
          omitted++;
        }
      }
      final cages = [for (final cage in c.cages) ?pdfName(cage, names)];
      blocks
        ..add(PdfHeading(named(c)))
        ..add(
          PdfBullets([
            if (cages.isNotEmpty) l10n.reportCages(cages.join(', ')),
            l10n.reportAverage(pct(c.hdpAverage)),
            if (c.feedGPerBird case final feed?)
              l10n.reportFeed(decimal(feed, 0))
            else
              l10n.reportFeedNone,
            if (c.eggs != null) l10n.reportEggDays(c.eggDays),
            if (c.status case final s?) l10n.reportStatus(status(s)),
            if (c.advice case final advice?) statusAdviceText(l10n, advice),
            if (c.vetOpen) l10n.reportVetOpen,
          ]),
        );
      if (notes.isNotEmpty) {
        blocks
          ..add(PdfText(l10n.reportNotesTitle))
          ..add(PdfBullets(notes));
      }
      if (omitted > 0) blocks.add(PdfText(l10n.reportNotesOmitted(omitted)));
    }
  }
  return ReportDocument(blocks, footer: l10n.reportFooter);
}
