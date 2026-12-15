// O-03 weekly report PDF (T4-03 · P1, M1): the report read from a database,
// its document and PDF, the pagination and the screen.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/app/router.dart' show routerProvider;
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/report/weekly_report.dart';
import 'package:sobat_bebek/features/cage/providers.dart' show VetFlags;
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/referral/pdf/pdf_blocks.dart';
import 'package:sobat_bebek/features/referral/pdf/referral_pdf.dart';
import 'package:sobat_bebek/features/referral/pdf/referral_share.dart';
import 'package:sobat_bebek/features/report/report_share.dart';
import 'package:sobat_bebek/features/report/weekly_report_document.dart';
import 'package:sobat_bebek/features/report/weekly_report_loader.dart';

import '../support/dashboard_seed.dart';
import '../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;

  Future<void> farm({
    bool history = true,
    String? note,
    int noteDay = 87,
  }) async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, estimateParams());
    if (!history) return;
    final id = await seedHistory(db, store);
    if (note != null) {
      await store.saveDay(id, historyDay(noteDay), (
        eggsWhole: 60,
        eggsCracked: 1,
        feedKg: 16,
        deaths: 0,
        culls: null,
        added: null,
        note: note,
      ));
    }
  }

  Future<LoadedReport> load(DateTime to) => loadWeeklyReport(
    db,
    to: to,
    cases: const [],
    flags: const VetFlags(),
    unjudged: const {},
  );

  ReportDocument document(LoadedReport r, {String? blocked}) =>
      weeklyReportDocument(
        r.report,
        farmName: r.farmName,
        l10n: l10n,
        blocklist: diskBlocklist(),
      );

  /// The words drawn in an uncompressed PDF.
  List<String> drawn(List<int> bytes) => [
    for (final m in RegExp(
      r'\[\(((?:\\.|[^\\)])*)\)\]TJ',
    ).allMatches(latin1.decode(bytes)))
      m[1]!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e[1]!),
  ];

  int pages(List<int> bytes) =>
      RegExp(r'/Type\s*/Page(?!s)').allMatches(latin1.decode(bytes)).length;

  test('P1 O-03 the week of today as a PDF, all of it scanned', () async {
    await farm(note: 'Pakan baru datang');
    final loaded = await load(today);
    final doc = document(loaded);
    for (final expected in [
      l10n.reportTitle,
      l10n.reportFarm('Uji'),
      l10n.reportWeek('04/03/2026', '10/03/2026'),
      l10n.reportFooter,
      l10n.reportNoteLine('08/03/2026', 'Pakan baru datang'),
    ]) {
      expect(doc.text, contains(expected));
    }
    expect(doc.text, isNot(matches(RegExp(r'\b[ACE][1-9]\b'))));
    expect(diskBlocklist().find(doc.text), isEmpty);

    final bytes = await blocksPdf(
      doc.blocks,
      footer: doc.footer,
      compress: false,
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(pages(bytes), 1);
    final words = drawn(bytes);
    expect(words, containsAll(['Laporan', 'mingguan', 'Kandang']));
    final scanned = doc.text.split(RegExp(r'\s+')).toSet();
    expect(words.where((w) => !scanned.contains(w) && w != '1/1'), isEmpty);
  });

  test('P1 O-03 a week without records says belum dicatat, never 0', () async {
    await farm();
    // Days 35 to 41 of the history have no record.
    final loaded = await load(historyDay(41));
    final c = loaded.report.cohorts.single;
    expect(
      [c.deaths, c.eggs, c.hdp7, c.hdpAverage, c.feedGPerBird],
      [null, null, null, null, null],
    );
    final doc = document(loaded);
    final overview = doc.blocks.whereType<PdfTable>().first;
    expect(overview.rows.first.sublist(3, 6), [
      l10n.reportNotRecorded,
      l10n.reportNotRecorded,
      l10n.reportNotRecorded,
    ]);
    expect(doc.text, contains(l10n.reportFeedNone));
  });

  test('P1 O-03 this week and the week before by hand', () async {
    await farm();
    final to = historyDay(60);
    final c = (await load(to)).report.cohorts.single;
    expect(c.hdp7, isNotNull);
    // Hand math: 455 eggs over 7 days of 97 birds.
    expect(c.hdp7, closeTo(455 / 679 * 100, 1e-9));
    // 456 eggs; 98 birds on five days and 97 on two.
    expect(c.hdp7Before, closeTo(456 / 684 * 100, 1e-9));
  });

  test('P1 O-03 a note that matches the blocklist is left out', () async {
    await farm(note: 'Beri ${blockedWord()} dua kali');
    final doc = document(await load(today));
    expect(doc.text, isNot(contains(blockedWord())));
    expect(doc.text, contains(l10n.reportNotesOmitted(1)));
    expect(diskBlocklist().find(doc.text), isEmpty);
  });

  test('P1 O-03 a farm without kelompok has a clear empty report', () async {
    await farm(history: false);
    final loaded = await load(today);
    expect(loaded.report.isEmpty, isTrue);
    final doc = document(loaded);
    expect(doc.text, contains(l10n.reportEmpty));
    expect(doc.blocks.whereType<PdfTable>(), isEmpty);
    final bytes = await blocksPdf(
      doc.blocks,
      footer: doc.footer,
      compress: false,
    );
    expect(pages(bytes), 1);
  });

  test('P1 O-03 many kelompok break over pages and none is lost', () async {
    ReportCohort cohort(int i) => ReportCohort(
      name: 'Kandang $i',
      cohort: (
        arrivalDate: today.subtract(const Duration(days: 20)),
        ageAtArrivalWk: 30,
        startCount: 1000 + i,
        closedDate: null,
      ),
      records: [
        for (var b = 19; b >= 0; b--)
          (
            date: today.subtract(Duration(days: b)),
            eggsWhole: 800,
            eggsCracked: 5,
            feedKg: 100.0,
            deaths: 1,
            culls: null,
            added: null,
          ),
      ],
      notes: {today: 'Catatan kandang $i'},
      cages: ['Blok $i'],
    );
    final report = weeklyReport(
      cohorts: [for (var i = 0; i < 200; i++) cohort(i)],
      to: today,
      params: const IndicatorParams(minObservedDays: 5),
    );
    final doc = weeklyReportDocument(
      report,
      farmName: 'Uji',
      l10n: l10n,
      blocklist: diskBlocklist(),
    );
    final bytes = await blocksPdf(
      doc.blocks,
      footer: doc.footer,
      compress: false,
    );
    final words = drawn(bytes).join(' ');
    expect(pages(bytes), greaterThan(20)); // past the default page limit
    for (final i in [0, 100, 199]) {
      expect(words, contains('Kandang $i'));
    }
    expect(words, contains(l10n.reportTotal.split(' ').first));
  });

  test('P1 O-03 a note keeps only what the font can draw', () {
    expect(pdfNote('Telur  bagus\n\u{1F986} hari ini'), 'Telur bagus hari ini');
    expect(pdfNote('\u{1F986}'), isNull);
    expect(pdfNote('x' * 1000)!.length, 300);
    expect(groupedInt(1234567), '1.234.567');
    expect(groupedInt(12), '12');
  });

  Future<int> logged() async =>
      (await db
              .customSelect(
                "SELECT count(*) AS n FROM audit_log WHERE kind = '$weeklyReportShareKind'",
              )
              .getSingle())
          .read<int>('n');

  ProviderContainer phone(ShareResultStatus status, List<File> sent) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        referralShareProvider.overrideWithValue((file) async {
          expect(file.readAsBytesSync().sublist(0, 5), '%PDF-'.codeUnits);
          expect(file.path, contains('laporan-mingguan-sobatbebek-2026-03-10'));
          sent.add(file);
          return status;
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'P1 O-03 a share makes the file, sends it, logs it and removes it',
    () async {
      await farm();
      final sent = <File>[];
      final share = phone(
        ShareResultStatus.success,
        sent,
      ).read(reportShareProvider);
      expect(await share.share(0), ShareResultStatus.success);
      expect(sent, hasLength(1));
      expect(sent.single.existsSync(), isFalse);
      expect(await logged(), 1);
    },
  );

  test('P1 O-03 a closed share sheet logs nothing', () async {
    await farm();
    final sent = <File>[];
    final share = phone(
      ShareResultStatus.dismissed,
      sent,
    ).read(reportShareProvider);
    expect(await share.share(0), ShareResultStatus.dismissed);
    expect(await logged(), 0);
    expect(sent.single.existsSync(), isFalse);
  });

  test('P1 O-03 a log that fails does not fail the share', () async {
    await farm();
    await db.customStatement(
      'CREATE TRIGGER no_log BEFORE INSERT ON audit_log '
      "WHEN NEW.kind = '$weeklyReportShareKind' "
      "BEGIN SELECT RAISE(ABORT, 'no'); END",
    );
    final share = phone(
      ShareResultStatus.success,
      [],
    ).read(reportShareProvider);
    expect(await share.share(0), ShareResultStatus.success);
  });

  test('P1 O-03 a note blocked only as the line drawn is left out, the report stays', () async {
    final unit = unitOnlyAfterNumber(diskBlocklist());
    await farm(note: '$unit sehari');
    // Checked as written after "dd/mm/yyyy:" too; either way the report is made.
    final doc = document(await load(today));
    expect(diskBlocklist().find(doc.text), isEmpty);
  });

  test(
    'P1 O-03 unreadable or open vet flags hold the kelompok, no advice',
    () async {
      await farm();
      final id = (await db.cohortDao.all()).single.id;
      for (final flags in [
        const VetFlags(unreadable: true),
        VetFlags(cohorts: {id}),
      ]) {
        final loaded = await loadWeeklyReport(
          db,
          to: today,
          cases: const [],
          flags: flags,
          unjudged: const {},
        );
        final c = loaded.report.cohorts.single;
        expect((c.vetOpen, c.advice), (true, null));
        expect(document(loaded).text, contains(l10n.reportVetOpen));
      }
      expect((await load(today)).report.cohorts.single.vetOpen, isFalse);
    },
  );

  test('P1 O-03 a kelompok closed in the week says so', () async {
    await farm();
    await store.closeCohort((await db.cohortDao.all()).single.id);
    final doc = document(await load(today));
    expect(doc.text, contains(l10n.reportClosedOn('Kandang A', '10/03/2026')));
  });

  testWidgets('P1 O-03 the screen: week, kelompok, back a week', (
    tester,
  ) async {
    await farm();
    usePhone(tester);
    await pumpRecordApp(tester, db, params: estimateParams());
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.reportOpen);
    expect(
      find.text(l10n.reportWeek('04/03/2026', '10/03/2026')),
      findsOneWidget,
    );
    expect(find.text('Kandang A'), findsOneWidget);
    expect(find.text(l10n.reportShare), findsOneWidget);
    // Not forward past today.
    await tester.tap(find.byTooltip(l10n.reportNextWeek));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.reportWeek('04/03/2026', '10/03/2026')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(l10n.reportPrevWeek));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.reportWeek('25/02/2026', '03/03/2026')),
      findsOneWidget,
    );
  });

  testWidgets('P1 O-03 the screen of a farm without kelompok', (tester) async {
    await farm(history: false);
    usePhone(tester);
    await pumpRecordApp(tester, db, params: estimateParams());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SobatBebekApp)),
    );
    container.read(routerProvider).go('/report');
    await tester.pumpAndSettle();
    expect(find.text(l10n.reportEmpty), findsOneWidget);
    expect(find.text(l10n.reportShare), findsNothing);
  });
}
