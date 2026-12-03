// R4 referral summary PDF (T2-07 · O-04): what goes in, the blocklist scan and
// what a share stores.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/referral/pdf/referral_document.dart';
import 'package:sobat_bebek/features/referral/pdf/referral_pdf.dart';
import 'package:sobat_bebek/features/referral/pdf/referral_share.dart';

import '../../tool/check_blocklist.dart' show blocklistPath;
import '../../tool/scenario_files.dart' show readJson;
import '../support/case_seed.dart';
import '../support/record_app.dart';

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('referral_test_'));
  tearDown(() => folder.deleteSync(recursive: true));

  /// A referred case (sudden deaths) in a database file.
  Future<({AppDatabase db, RecordStore store, String caseId, String cohort})>
  referred({
    String name = 'Kandang A',
    Clock clock = const FixedClock(),
  }) async {
    final seed = await seedCase(
      deaths: 5,
      feed: true,
      switched: true,
      name: name,
      clock: clock,
      executor: NativeDatabase(File('${folder.path}/app.sqlite')),
    );
    addTearDown(seed.db.close);
    return (
      db: seed.db,
      store: seed.store,
      caseId: (await seed.db.caseDao.all()).single.id,
      cohort: seed.cohort,
    );
  }

  Future<ReferralDocument> write(
    AppDatabase db,
    String caseId, {
    Blocklist? blocklist,
  }) => referralDocument(
    db,
    caseId,
    l10n: l10n,
    blocklist: blocklist ?? diskBlocklist(),
  );

  ProviderContainer phone(
    AppDatabase db,
    ShareResultStatus status, {
    Blocklist? blocklist,
    List<File>? sent,
  }) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => caseParams()),
        blocklistProvider.overrideWith(
          (ref) async => blocklist ?? diskBlocklist(),
        ),
        referralShareProvider.overrideWithValue((file) async {
          expect(file.existsSync(), isTrue);
          sent?.add(file);
          return status;
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<int> logged(AppDatabase db) async =>
      (await db
              .customSelect(
                "SELECT count(*) AS n FROM audit_log WHERE kind = '$referralShareKind'",
              )
              .getSingle())
          .read<int>('n');

  /// The words drawn in an uncompressed PDF.
  List<String> drawn(List<int> bytes) => [
    for (final m in RegExp(
      r'\[\(((?:\\.|[^\\)])*)\)\]TJ',
    ).allMatches(latin1.decode(bytes)))
      m[1]!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e[1]!),
  ];

  test('R4 O-04 the PDF of a referred case, all of it scanned', () async {
    final c = await referred();
    final doc = await write(c.db, c.caseId);
    for (final expected in [
      l10n.pdfTitle,
      l10n.pdfCohort('Kandang A'),
      l10n.pdfReasonDeaths,
      '${l10n.pdfSignNerve} ${l10n.pdfSignUnknown}',
      l10n.evidenceSwitched,
      l10n.pdfTopicVisual,
      l10n.pdfCausesTitle,
      // Recorded: 40 whole, 0 cracked, 11 kg, 5 dead; culls never.
      '10/03/2026 40 0 11 5 ${l10n.pdfNotRecorded}',
    ]) {
      expect(doc.text, contains(expected));
    }
    expect(doc.text, isNot(matches(RegExp(r'\b[ACE][1-9]\b'))));
    expect(diskBlocklist().find(doc.text), isEmpty);

    final bytes = await referralPdf(doc, compress: false);
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    final words = drawn(bytes);
    expect(words, containsAll(['Ringkasan', 'Kandang', 'mendadak']));
    // Nothing is drawn that was not scanned.
    final scanned = doc.text.split(RegExp(r'\s+')).toSet();
    expect(words.where((w) => !scanned.contains(w)), isEmpty);
    expect(diskBlocklist().find(words.join(' ')), isEmpty);
    final out = Platform.environment['REFERRAL_PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(await referralPdf(doc));
  });

  test('R4 O-04 a closed cohort is summarised up to its closing', () async {
    final clock = MovingClock();
    final c = await referred(clock: clock);
    await c.store.closeCohort(c.cohort);
    clock.now = clock.now.add(const Duration(days: 30));
    final doc = await write(c.db, c.caseId);
    expect(doc.text, contains(l10n.pdfIntro('09/04/2026')));
    expect(doc.text, contains(l10n.pdfAgeClosed('10/03/2026', 33)));
    expect(doc.text, contains(l10n.pdfLiveClosed('10/03/2026', 100)));
    expect(doc.text, isNot(contains(l10n.pdfLive(100))));
    final chart = doc.blocks.whereType<PdfChart>().single;
    expect(
      (chart.to, chart.values.length, chart.values.last),
      ('10/03/2026', 23, 40),
    );
    final table = doc.blocks.whereType<PdfTable>().last;
    expect((table.rows.length, table.rows.last.first), (14, '10/03/2026'));
    expect(doc.text, contains('07/03/2026: ${l10n.eventFeedSudden}'));
    expect(diskBlocklist().find(doc.text), isEmpty);
  });

  /// A referred case with a summary already kept, and what must stay of it.
  Future<
    ({
      AppDatabase db,
      CaseService service,
      String caseId,
      ReferralRow row,
      File file,
    })
  >
  kept() async {
    final c = await referred();
    final service = CaseService(
      c.db,
      farmId: c.store.farmId,
      blocklist: diskBlocklist(),
    );
    final ruleIds = (await c.db.referralDao.all()).single.ruleIds;
    await service.recordReferralShare(
      c.caseId,
      ruleIds: ruleIds,
      text: 'a',
      pdf: Uint8List.fromList([1]),
    );
    final row = (await c.db.referralDao.all()).single;
    final file = File('${folder.path}/${row.pdfPath}');
    expect(file.readAsBytesSync(), [1]);
    return (db: c.db, service: service, caseId: c.caseId, row: row, file: file);
  }

  /// The names in the folder the summaries are kept in.
  List<String> names() => [
    for (final f in Directory('${folder.path}/media/referral').listSync())
      f.uri.pathSegments.last,
  ];

  test('R4 O-04 a newer summary replaces the kept one', () async {
    final k = await kept();
    await k.service.recordReferralShare(
      k.caseId,
      ruleIds: k.row.ruleIds,
      text: 'b',
      pdf: Uint8List.fromList([2]),
    );
    expect(k.file.readAsBytesSync(), [2]);
    expect(names(), ['${k.row.id}.pdf']);
  });

  test('R4 O-04 a stale summary leaves the kept one', () async {
    final k = await kept();
    await k.service.recordReferralShare(
      k.caseId,
      ruleIds: '["other"]',
      text: 'b',
      pdf: Uint8List.fromList([2]),
    );
    expect(k.file.readAsBytesSync(), [1]);
    expect(names(), ['${k.row.id}.pdf']);
    final row = (await k.db.referralDao.all()).single;
    expect((row.pdfPath, row.sharedAt), (k.row.pdfPath, k.row.sharedAt));
    expect(await logged(k.db), 2);
  });

  test('R4 O-04 a share that cannot be logged leaves the kept one', () async {
    final k = await kept();
    await k.db.customStatement(
      'CREATE TRIGGER no_log BEFORE INSERT ON audit_log '
      "BEGIN SELECT RAISE(ABORT, 'no'); END",
    );
    await expectLater(
      k.service.recordReferralShare(
        k.caseId,
        ruleIds: k.row.ruleIds,
        text: 'b',
        pdf: Uint8List.fromList([2]),
      ),
      throwsA(anything),
    );
    expect(k.file.readAsBytesSync(), [1]);
    expect(names(), ['${k.row.id}.pdf']);
    final row = (await k.db.referralDao.all()).single;
    expect((row.pdfPath, row.updatedAt), (k.row.pdfPath, k.row.updatedAt));
  });

  test('R4 O-04 a referral id that is no UUID names no file', () async {
    final c = await referred();
    await c.db.customStatement("UPDATE referral SET id = '../../escaped'");
    await phone(
      c.db,
      ShareResultStatus.success,
    ).read(referralPdfControllerProvider).share(c.caseId);
    final row = (await c.db.referralDao.all()).single;
    expect(row.pdfPath, isNull);
    expect(row.sharedAt, isNotNull);
    expect(
      folder.listSync(recursive: true).where((f) => f.path.contains('escaped')),
      isEmpty,
    );
    expect(await logged(c.db), 1);
  });

  test('R4 O-04 a day without eggs is a gap, not 0 and not bridged', () async {
    expect(chartRuns([70, null, null, 0, 40, null]), [
      [(0, 70.0)],
      [(3, 0.0), (4, 40.0)],
    ]);
    final c = await referred();
    final record = (await c.db.dailyRecordDao.forCohort(c.cohort))
        .singleWhere((r) => r.date == yesterday);
    await c.db.dailyRecordDao.softDelete(record.id);
    final doc = await write(c.db, c.caseId);
    final chart = doc.blocks.whereType<PdfChart>().single;
    expect(chart.values.last, 40);
    expect(chart.values[chart.values.length - 2], isNull);
    expect(doc.text, contains('09/03/2026 ${l10n.pdfNotRecorded}'));
  });

  test('R4 O-04 blocked names and notes are left out', () async {
    final word = blockedWord();
    final c = await referred(name: 'Kandang $word');
    await c.db.farmDao.edit(
      (await c.db.farmDao.current())!.id,
      FarmsCompanion(name: Value('Farm $word')),
    );
    await c.db.eventDao.add(
      EventsCompanion(
        farmId: Value((await c.db.farmDao.current())!.id),
        cohortId: Value(c.cohort),
        date: Value(today),
        type: const Value(EventType.feedChangeGradual),
        detailsJson: Value(jsonEncode({'note': 'beri $word'})),
      ),
    );
    final doc = await write(c.db, c.caseId);
    expect(doc.text, isNot(contains(word)));
    expect(doc.text, contains(l10n.pdfCohort(l10n.pdfNameOmitted)));
    expect(doc.text, contains(l10n.eventFeedGradual));
  });

  test('R4 O-04 a name the font cannot draw is left out', () async {
    final c = await referred(name: 'Kandang ā');
    final doc = await write(c.db, c.caseId);
    expect(doc.text, contains(l10n.pdfCohort(l10n.pdfNameOmitted)));
  });

  test('R4 O-04 a share keeps the PDF under media and logs it', () async {
    final c = await referred();
    final sent = <File>[];
    final status = await phone(
      c.db,
      ShareResultStatus.success,
      sent: sent,
    ).read(referralPdfControllerProvider).share(c.caseId);
    expect(status, ShareResultStatus.success);
    final row = (await c.db.referralDao.all()).single;
    expect(row.pdfPath, 'media/referral/${row.id}.pdf');
    expect(row.sharedAt, const FixedClock().nowUtc());
    expect(File('${folder.path}/${row.pdfPath}').existsSync(), isTrue);
    expect(sent.single.parent.existsSync(), isFalse, reason: 'temp copy');
    expect(await logged(c.db), 1);
  });

  for (final (status, entries) in [
    (ShareResultStatus.dismissed, 0),
    (ShareResultStatus.unavailable, 1),
  ]) {
    test('R4 O-04 a share ${status.name} keeps no PDF', () async {
      final c = await referred();
      final sent = <File>[];
      await phone(
        c.db,
        status,
        sent: sent,
      ).read(referralPdfControllerProvider).share(c.caseId);
      final row = (await c.db.referralDao.all()).single;
      expect((row.pdfPath, row.sharedAt), (null, null));
      expect(Directory('${folder.path}/media').existsSync(), isFalse);
      expect(sent.single.parent.existsSync(), isFalse);
      expect(await logged(c.db), entries);
    });
  }

  test('R4 O-04 a blocked summary is not saved or shared', () async {
    final c = await referred();
    // The shipped list, also refusing a word of the app's own PDF text.
    final json = readJson(blocklistPath);
    (json['terms'] as Map<String, dynamic>)['test'] = ['ringkasan'];
    final strict = Blocklist.fromJson(json);
    final sent = <File>[];
    await expectLater(
      phone(
        c.db,
        ShareResultStatus.success,
        blocklist: strict,
        sent: sent,
      ).read(referralPdfControllerProvider).share(c.caseId),
      throwsA(isA<ReferralTextBlocked>()),
    );
    expect(sent, isEmpty);
    expect((await c.db.referralDao.all()).single.pdfPath, isNull);
    expect(await logged(c.db), 0);
  });
}
