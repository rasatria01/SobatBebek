// R4 referral summary (T2-07 · O-04): what goes into the PDF for the vet. Every
// string of the PDF is in this model, so that all of it is scanned against the
// R4 blocklist before it is drawn. Only wording of the app and filtered names go
// in: day and event notes are left out. No treatment advice. Missing data is
// written as unknown, never as 0. Offline, no LLM.
import 'dart:convert';

import '../../../core/clock.dart';
import '../../../data/database.dart';
import '../../../data/record_store.dart';
import '../../../domain/indicators/indicators.dart';
import '../../../domain/orchestrator/case_pipeline.dart';
import '../../../domain/orchestrator/planner.dart';
import '../../../domain/reasoning/bn.dart';
import '../../../domain/reasoning/referral.dart';
import '../../../domain/reasoning/utility.dart';
import '../../../domain/record_types.dart';
import '../../../domain/safety/blocklist.dart';
import '../../../l10n/app_localizations.dart';
import '../../case/case_text.dart';
import '../../case/providers.dart' show caseDate;
import '../../dashboard/trend_chart.dart' show decimal;

// Layout, not parameters.
const _chartDays = 60, _tableDays = 14, _causes = 3;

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

class ReferralDocument {
  const ReferralDocument(this.blocks, {required this.ruleIds});

  final List<PdfBlock> blocks;

  /// The referral's rules as stored when this was written.
  final String ruleIds;

  String get text => [for (final b in blocks) ...b.lines].join('\n');
}

/// The summary may not be made: its text matches the R4 blocklist.
class ReferralTextBlocked implements Exception {
  const ReferralTextBlocked();

  @override
  String toString() => 'ReferralTextBlocked';
}

/// The summary of a referred case, with all of its text passed by [blocklist].
/// Names that do not pass are left out. Throws [ReferralTextBlocked], or
/// StateError for a case without a referral.
Future<ReferralDocument> referralDocument(
  AppDatabase db,
  String caseId, {
  required AppLocalizations l10n,
  required Blocklist blocklist,
}) => db.transaction(() async {
  // A name may also match only next to what stands around it.
  for (final names in [blocklist, null]) {
    final doc = await _write(db, caseId, l10n, names);
    if (!blocklist.isBlocked(doc.text)) return doc;
  }
  throw const ReferralTextBlocked();
});

/// A name the PDF may carry: it passes as in a warning and the built-in font,
/// which is Latin-1, can draw it. [blocklist] null passes none.
String? _name(String name, Blocklist? blocklist) =>
    name.trim().isNotEmpty &&
        name.runes.every(
          (r) => r >= 0x20 && r <= 0x7e || r >= 0xa0 && r <= 0xff,
        )
    ? shownCohortName(name, blocklist)
    : null;

String _date(DateTime d) =>
    '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';

Future<ReferralDocument> _write(
  AppDatabase db,
  String caseId,
  AppLocalizations l10n,
  Blocklist? names,
) async {
  final row =
      await db.caseDao.byId(caseId) ?? (throw StateError('no case $caseId'));
  final referral =
      (await db.referralDao.all())
          .where((r) => r.caseId == caseId)
          .firstOrNull ??
      (throw StateError('case $caseId has no referral'));
  final assessment = assessmentFromJson(jsonDecode(row.posteriorJson!));
  final stored = row.signsJson;
  // With signs saved but not judged yet.
  final signs = mergeSigns(
    CaseInputs.fromJson(jsonDecode(row.inputsJson!)).signs,
    stored == null ? noSigns : signsFromJson(jsonDecode(stored)),
  );
  final farm = (await db.farmDao.current())!;
  final records = RecordStore(db, farmId: farm.id);
  final cohort = await records.cohort(row.cohortId);
  final days = {
    for (final r in await db.dailyRecordDao.forCohort(cohort.id)) r.date: r,
  };
  final today = db.clock.today();
  final closed = switch (cohort.closedAt) {
    final at? => jakartaDate(at),
    null => null,
  };
  // A closed cohort is summarised up to its closing, not up to today.
  final end = records.lastDay(cohort);
  var from = end.subtract(const Duration(days: _chartDays - 1));
  if (from.isBefore(cohort.arrivalDate)) from = cohort.arrivalDate;
  final indicators = [
    for (final d in computeIndicators(
      cohort: (
        arrivalDate: cohort.arrivalDate,
        ageAtArrivalWk: cohort.ageAtArrivalWk,
        startCount: cohort.startCount,
        closedDate: closed,
      ),
      records: [for (final r in days.values) dayInput(r)],
      through: end,
      params: (await records.thresholds()).indicators,
    ))
      if (!d.date.isBefore(from)) d,
  ];
  final hdp = [for (final d in indicators) d.hdp];
  final now = indicators.lastOrNull;
  final highest = hdp.nonNulls.fold(0.0, (a, b) => b > a ? b : a);
  final maxY = highest > 100 ? (highest / 20).ceil() * 20.0 : 100.0;
  final feedChanges = [
    for (final e in await records.events(cohort.id))
      if (!e.date.isBefore(from) && !e.date.isAfter(end))
        if (e.type == EventType.feedChangeSudden)
          '${_date(e.date)}: ${l10n.eventFeedSudden}'
        else if (e.type == EventType.feedChangeGradual)
          '${_date(e.date)}: ${l10n.eventFeedGradual}',
  ];

  String cell(num? v) => switch (v) {
    null => l10n.pdfNotRecorded,
    int() => '$v',
    _ => decimal(v.toDouble(), 2),
  };
  String sign(bool? told) => switch (told) {
    true => l10n.pdfSignPresent,
    false => l10n.pdfSignAbsent,
    null => l10n.pdfSignUnknown,
  };

  final causes = assessment.causes.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final farmName = _name(farm.name, names);

  return ReferralDocument(ruleIds: referral.ruleIds, [
    PdfHeading(l10n.pdfTitle, title: true),
    PdfText(l10n.pdfIntro(_date(today))),
    if (farmName != null) PdfText(l10n.pdfFarm(farmName)),
    PdfText(l10n.pdfCohort(_name(cohort.name, names) ?? l10n.pdfNameOmitted)),
    PdfText(l10n.pdfCaseDate(_date(caseDate(row)))),
    PdfText(l10n.pdfArrival(_date(cohort.arrivalDate), cohort.startCount)),
    PdfText(switch (now?.ageWk) {
      null => l10n.ageUnknown,
      final weeks when closed != null => l10n.pdfAgeClosed(
        _date(closed),
        weeks,
      ),
      final weeks => l10n.pdfAge(weeks),
    }),
    PdfText(switch (now?.liveStart) {
      null => l10n.pdfLiveUnknown,
      final live when closed != null => l10n.pdfLiveClosed(_date(closed), live),
      final live => l10n.pdfLive(live),
    }),

    PdfHeading(l10n.pdfReasonsTitle),
    PdfBullets([
      for (final rule in ReferralRule.values)
        if (assessment.referral.fired.contains(rule))
          switch (rule) {
            ReferralRule.suddenDeaths => l10n.pdfReasonDeaths,
            ReferralRule.nerveSigns => l10n.pdfReasonNerve,
            ReferralRule.illnessLikely => l10n.pdfReasonIllness,
            ReferralRule.bleedingOrBreathing => l10n.pdfReasonBleedingBreathing,
            ReferralRule.asksForTreatment => l10n.pdfReasonHelp,
          },
    ]),

    PdfHeading(l10n.pdfSignsTitle),
    PdfTable(
      [l10n.pdfColSign, l10n.pdfColState],
      [
        [l10n.pdfSignNerve, sign(signs.nerve)],
        [l10n.pdfSignBleeding, sign(signs.bleeding)],
        [l10n.pdfSignBreathing, sign(signs.breathing)],
      ],
    ),

    PdfHeading(l10n.pdfChartTitle),
    if (hdp.nonNulls.isEmpty)
      PdfText(l10n.pdfChartEmpty)
    else ...[
      PdfChart(
        values: hdp,
        maxY: maxY,
        yLabels: [
          for (var i = 4; i >= 0; i--) l10n.percent(decimal(maxY * i / 4)),
        ],
        from: _date(from),
        to: _date(end),
      ),
      PdfText(l10n.pdfGapNote),
    ],

    PdfHeading(l10n.pdfRecordsTitle(_tableDays)),
    PdfTable(
      [
        l10n.pdfColDate,
        l10n.pdfColWhole,
        l10n.pdfColCracked,
        l10n.pdfColFeed,
        l10n.pdfColDeaths,
        l10n.pdfColCulls,
      ],
      [
        for (var i = _tableDays - 1; i >= 0; i--)
          if (end.subtract(Duration(days: i)) case final d
              when !d.isBefore(cohort.arrivalDate))
            [
              _date(d),
              cell(days[d]?.eggsWhole),
              cell(days[d]?.eggsCracked),
              cell(days[d]?.feedKg),
              cell(days[d]?.deaths),
              cell(days[d]?.culls),
            ],
      ],
    ),
    PdfHeading(l10n.pdfFeedChanges),
    if (feedChanges.isEmpty)
      PdfText(l10n.pdfNoFeedChanges)
    else
      PdfBullets(feedChanges),

    PdfHeading(l10n.pdfEvidenceTitle),
    if (assessment.observed.isEmpty)
      PdfText(l10n.pdfEvidenceNone)
    else
      PdfBullets([
        for (final id in EvidenceId.values)
          if (assessment.observed[id] case final abnormal?)
            evidenceText(l10n, id, abnormal),
      ]),

    PdfHeading(l10n.pdfUnknownTitle),
    PdfBullets([
      for (final id in EvidenceId.values)
        if (!assessment.observed.containsKey(id))
          switch (id) {
            EvidenceId.e1 => l10n.pdfTopicDrop,
            EvidenceId.e2 => l10n.pdfTopicExpected,
            EvidenceId.e3 => l10n.pdfTopicCracks,
            EvidenceId.e4 => l10n.pdfTopicFeed,
            EvidenceId.e5 => l10n.pdfTopicDeaths,
            EvidenceId.e6 => l10n.pdfTopicWeather,
            EvidenceId.e7 => l10n.pdfTopicSymptoms,
            EvidenceId.e8 => l10n.pdfTopicVisual,
            EvidenceId.e9 => l10n.pdfTopicSwitched,
          },
      if (assessment.referral.unchecked.contains(ReferralRule.suddenDeaths))
        l10n.uncheckedDeaths,
      if (assessment.referral.unchecked.contains(ReferralRule.illnessLikely))
        l10n.uncheckedIllness,
    ]),
    PdfText(l10n.pdfNoPhotos),

    PdfHeading(l10n.pdfCausesTitle),
    PdfBullets([for (final c in causes.take(_causes)) causeText(l10n, c.key)]),
    if (assessment.confidence case final confidence?)
      PdfText(switch (confidence) {
        Confidence.tinggi => l10n.pdfConfidenceHigh,
        Confidence.sedang => l10n.pdfConfidenceMedium,
        Confidence.rendah => l10n.pdfConfidenceLow,
      }),
    PdfText(l10n.pdfCausesNote),
  ]);
}
