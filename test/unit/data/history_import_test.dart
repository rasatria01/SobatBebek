// P1 CSV history import (D-04): the file format, all-or-nothing and gaps.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/import/history_csv.dart';
import 'package:sobat_bebek/data/import/history_import.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../../tool/check_blocklist.dart';
import '../../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late String a;

  DateTime march(int d) => DateTime.utc(2026, 3, d);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    store = await newFarm(db, diskParams());
    a = await newCohort(store); // arrived 1 March, 100 birds; today is 10 March
  });

  tearDown(() => db.close());

  Future<ImportReport> check(String csv, [String? cohort]) =>
      checkHistory(store, cohort ?? a, utf8.encode(csv));

  List<(int?, ImportProblem)> problems(ImportReport r) => [
    for (final e in r.errors) (e.row, e.problem),
  ];

  List<(int?, ImportProblem)> parsed(String csv) => [
    for (final e in parseHistoryCsv(utf8.encode(csv)).errors)
      (e.row, e.problem),
  ];

  test('P1 D-04 the sample file imports three months cleanly', () async {
    final bytes = File('docs/sample-history.csv').readAsBytesSync();
    expect(loadBlocklist('.').find(utf8.decode(bytes)), isEmpty);
    final id = await store.createCohort(
      name: 'Riwayat',
      breedId: 'placeholder',
      arrivalDate: DateTime.utc(2025, 12, 1),
      ageAtArrivalWk: 20,
      startCount: 100,
    );

    final report = await checkHistory(store, id, bytes);
    expect(report.errors, isEmpty);
    expect(report.warnings, isEmpty);
    // 99 days from 1 December to 9 March, three of them without a row.
    expect(report.rows, hasLength(96));
    await importHistory(store, id, report);

    final records = await db.dailyRecordDao.forCohort(id);
    expect(records, hasLength(96));
    expect(records.first.date, DateTime.utc(2025, 12, 1));
    expect(records.last.date, march(9));
    expect(records.first.eggsWhole, 62);
    expect(records[1].feedKg, 16.5);
    // 100 - 1 died - 2 culled + 5 added.
    expect((await store.summaries()).last.live, 102);
    expect(records.last.liveStart, 102);
    expect(
      records.singleWhere((r) => r.date == DateTime.utc(2026, 2, 2)).note,
      'Dua itik diafkir; kaki lemah',
    );
  });

  test('P1 D-04 empty cells and missing days stay unobserved', () async {
    final report = await check(
      'tanggal;telur_utuh;telur_retak;pakan_kg;mati\r\n'
      '02/03/2026;60;;;0\r\n'
      '03/03/2026;;;;\r\n' // a date alone is no record
      ';;;;\r\n'
      '05/03/2026;;;16,5;2\r\n',
    );
    expect(report.errors, isEmpty);
    expect(report.skipped, 1);
    await importHistory(store, a, report);

    final records = await db.dailyRecordDao.forCohort(a);
    expect(
      [
        for (final r in records)
          (r.date, r.eggsWhole, r.eggsCracked, r.feedKg, r.deaths, r.liveStart),
      ],
      [
        (march(2), 60, null, null, 0, 100),
        (march(5), null, null, 16.5, 2, 100),
      ],
    );
    expect((records.first.culls, records.first.added), (null, null));
    expect(records.first.note, isNull);
    expect(takesDefaults(records.first), isFalse);
  });

  test('P1 D-04 one bad row names the row and imports nothing', () async {
    final report = await check(
      'tanggal,telur_utuh\n'
      '2026-03-02,60\n'
      '2026-03-03,6o\n'
      '2026-03-04,61\n',
    );
    expect(problems(report), [(3, ImportProblem.badCount)]);
    expect(report.errors.single.value, '6o');
    await expectLater(importHistory(store, a, report), throwsStateError);
    expect(await db.dailyRecordDao.forCohort(a), isEmpty);
  });

  test('P1 D-04 a day with a record is never overwritten', () async {
    await store.saveDay(a, march(3), values(eggsWhole: 10));
    await store.addEvent(
      cohortId: a,
      date: march(4),
      type: EventType.birdsAdded,
      count: 5,
    );
    final report = await check(
      'tanggal,telur_utuh\n2026-03-02,60\n2026-03-03,61\n2026-03-04,62\n',
    );
    expect(problems(report), [
      (3, ImportProblem.dayTaken),
      (4, ImportProblem.dayTaken),
    ]);

    // The write refuses on its own too, and rolls the free day back.
    await expectLater(
      store.addDays(a, {
        march(2): values(eggsWhole: 60),
        march(3): values(eggsWhole: 61),
      }),
      throwsStateError,
    );
    final records = await db.dailyRecordDao.forCohort(a);
    expect([for (final r in records) r.eggsWhole], [10, null]);
  });

  test("P1 D-04 dates stay within the cohort's life", () async {
    final report = await check(
      'tanggal,mati\n28/02/2026,0\n01/03/2026,0\n11/03/2026,0\n',
    );
    expect(problems(report), [
      (2, ImportProblem.outsideLife),
      (4, ImportProblem.outsideLife),
    ]);

    await store.closeCohort(a);
    await expectLater(
      store.addDays(a, {march(2): values(deaths: 0)}),
      throwsStateError,
    );
  });

  test('P1 D-04 warnings flag the day and live_start follows it', () async {
    await store.saveDay(a, march(8), values(deaths: 50));
    final report = await check(
      'tanggal;telur_utuh;pakan_kg;afkir\n'
      '09/03/2026;51;;\n' // more eggs than the 50 - 40 birds left
      '02/03/2026;;1;60\n', // leaves too few for the 50 deaths on 8 March
    );
    expect(report.errors, isEmpty);
    expect(
      [
        for (final w in report.warnings)
          '${w.row.row} ${w.liveStart} ${w.found.map((f) => f.code).join(' ')}',
      ],
      ['3 100 feed_out_of_band culls_over_live', '2 0 eggs_over_live'],
    );
    await importHistory(store, a, report);
    final records = await db.dailyRecordDao.forCohort(a);
    expect([for (final r in records) r.liveStart], [100, 40, 0]);
    expect(confirmedFlags(records.first), [
      'feed_out_of_band',
      'culls_over_live',
    ]);
    expect(confirmedFlags(records.last), ['eggs_over_live']);
  });

  test('P1 D-04 comma files, BOM, CRLF and both date forms', () {
    final result = parseHistoryCsv([
      0xEF, 0xBB, 0xBF, // byte order mark
      ...utf8.encode(
        'Tanggal,Telur Utuh,pakan_kg,catatan,\r\n'
        '1/3/2026,60,"16,5","hujan, dingin",\r\n'
        '02-03-2026,61,16.25,,\r\n'
        '2026-03-03,,16,,', // no line end
      ),
    ]);
    expect(result.errors, isEmpty);
    expect(
      [
        for (final r in result.rows)
          (r.row, r.date, r.values.eggsWhole, r.values.feedKg, r.values.note),
      ],
      [
        (2, march(1), 60, 16.5, 'hujan, dingin'),
        (3, march(2), 61, 16.25, null),
        (4, march(3), null, 16.0, null),
      ],
    );
  });

  test('P1 D-04 what could be read two ways rejects the row', () {
    expect(
      parsed(
        'tanggal;telur_utuh;pakan_kg\n'
        '03/13/2026;1;1\n' // month first
        '31/02/2026;1;1\n'
        '01/03/26;1;1\n'
        '01/03/2026;1.250;1\n'
        '02/03/2026;-;1\n'
        '03/03/2026;1;1.250\n'
        '04/03/2026;1;1\n'
        '2026-03-04;1;1\n'
        '05/03/2026;1;1;\n',
      ),
      [
        (2, ImportProblem.badDate),
        (3, ImportProblem.badDate),
        (4, ImportProblem.badDate),
        (5, ImportProblem.badCount),
        (6, ImportProblem.badCount),
        (7, ImportProblem.badFeed),
        (9, ImportProblem.repeatedDate),
        (10, ImportProblem.extraCells),
      ],
    );
    // An unquoted decimal comma in a comma file shifts the cells.
    expect(parsed('tanggal,pakan_kg,mati\n2026-03-02,16,5,0\n'), [
      (2, ImportProblem.extraCells),
    ]);
    // A short row is trusted only with semicolons.
    expect(parsed('tanggal,mati,catatan\n2026-03-02,0\n'), [
      (2, ImportProblem.missingCells),
    ]);
    expect(parsed('tanggal;mati;catatan\n2026-03-02;0\n'), isEmpty);
    expect(parsed('tanggal,,mati\n2026-03-02,7,0\n'), [
      (2, ImportProblem.untitled),
    ]);
  });

  test('P1 D-04 a quote that swallows rows or line ends rejects the file', () {
    // Quotes around whole rows: trimmed, the cell would look harmless.
    expect(
      parsed(
        'tanggal,mati,catatan\n'
        '2026-03-02,0,"\n2026-03-03,5,x"\n'
        '2026-03-04,0,y\n',
      ),
      [(2, ImportProblem.lineBreak)],
    );
    // Unclosed, with one row after it and on the last row.
    expect(parsed('tanggal,catatan\n2026-03-02,"\n2026-03-03,b\n'), [
      (2, ImportProblem.lineBreak),
    ]);
    expect(parsed('tanggal,pakan_kg\n2026-03-02,"16\n'), [
      (2, ImportProblem.lineBreak),
    ]);
    expect(parsed('tanggal,pakan_kg\n2026-03-02,"16'), [
      (2, ImportProblem.lineBreak),
    ]);
    expect(parsed('tanggal,"mati\n"\n2026-03-02,0\n'), [
      (1, ImportProblem.lineBreak),
    ]);
  });

  test('P1 D-04 a file that cannot be used as a whole', () {
    expect(parsed(''), [(null, ImportProblem.noRows)]);
    expect(parsed('tanggal,mati\n'), [(null, ImportProblem.noRows)]);
    expect(parsed('date,mati\n2026-03-02,0\n'), [
      (1, ImportProblem.noDateColumn),
    ]);
    expect(parsed('tanggal,mti,mati,mati\n'), [
      (1, ImportProblem.unknownColumn),
      (1, ImportProblem.repeatedColumn),
    ]);
    expect(
      parseHistoryCsv([0xFF, 0xFE, 0x74]).errors.single.problem,
      ImportProblem.notText,
    );
    expect(
      parseHistoryCsv(List.filled(maxCsvBytes + 1, 32)).errors.single.problem,
      ImportProblem.tooBig,
    );
  });
}
