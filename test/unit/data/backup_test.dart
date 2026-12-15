// T1-13 backup export and restore: round trips, an older schema, what the file
// may not hold, and failures that must leave the current data as it was.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart'
    show RawValuesInsertable, Value, Variable, VirtualTableInfo;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/llm/app_llm.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sobat_bebek/core/app_version.dart';
import 'package:sobat_bebek/data/backup/backup.dart';
import 'package:sobat_bebek/data/backup/backup_format.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/extraction_service.dart';
import 'package:sobat_bebek/data/open.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/backup/providers.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../../drift/sobat_bebek/generated/schema_v1.dart' as v1;

import 'package:sobat_bebek/data/kb/library_store.dart';

import '../../drift/sobat_bebek/generated/schema_v8.dart' as v8;
import '../../drift/sobat_bebek/generated/schema_v9.dart' as v9;
import '../../support/llm_fake.dart';
import '../../support/record_app.dart';

void main() {
  late Directory dir;
  late File file;
  late AppDatabase db;
  late RecordStore store;
  late String cohort;

  /// A connection of its own isolate, as the app and the job have on a phone.
  AppDatabase open() {
    final opened = AppDatabase(
      NativeDatabase.createInBackground(file, setup: shareDatabaseFile),
      clock: const FixedClock(),
    );
    addTearDown(opened.close);
    return opened;
  }

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('sb_t113');
    addTearDown(() => dir.deleteSync(recursive: true));
    file = File('${dir.path}/sobat_bebek.sqlite');
    db = open();
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store);
    await store.saveDay(cohort, yesterday, values(eggsWhole: 60, feedKg: 16.5));
  });

  Future<Uint8List> export({String? passphrase}) =>
      exportBackup(db, appVersion: appVersion, passphrase: passphrase);

  Future<PreparedRestore> prepare(
    Uint8List bytes, {
    String? passphrase,
    List<ParamFile>? params,
  }) => prepareRestore(
    bytes,
    live: db,
    params: params ?? diskParams(),
    blocklist: diskBlocklist(),
    appVersion: appVersion,
    passphrase: passphrase,
  );

  /// Every row of every table, but for the entry a restore itself adds.
  Future<String> rows(AppDatabase on) async {
    final all = StringBuffer();
    for (final table in on.allTables) {
      final index = table is VirtualTableInfo;
      final found = await on
          .customSelect(
            'SELECT ${index ? 'rowid, ' : ''}* FROM "${table.actualTableName}" '
            'ORDER BY ${index ? 'rowid' : 'id'}',
          )
          .get();
      final kept = [
        for (final row in found)
          if (row.data['kind'] != backupRestoreKind) row.data,
      ];
      all.writeln('${table.actualTableName}: $kept');
    }
    return all.toString();
  }

  /// Changes the data after an export.
  Future<void> moveOn() async {
    await store.saveDay(cohort, today, values(eggsWhole: 55));
    await newCohort(store, name: 'Kandang B');
  }

  Map<String, Uint8List> unzip(Uint8List bytes) => {
    for (final f in ZipDecoder().decodeBytes(bytes)) f.name: f.content,
  };

  Uint8List zip(Map<String, List<int>> entries) {
    final archive = Archive();
    for (final MapEntry(:key, :value) in entries.entries) {
      archive.add(ArchiveFile.bytes(key, value));
    }
    return ZipEncoder().encodeBytes(archive);
  }

  List<int> manifest({
    int schema = 10,
    int format = 1,
    String? kind,
    String app = appVersion,
  }) => utf8.encode(
    jsonEncode({
      'format': kind ?? 'sobatbebek-backup',
      'format_version': format,
      'schema_version': schema,
      'app_version': app,
      'created_at': '2026-03-10T03:00:00.000Z',
    }),
  );

  /// A good backup whose database has been through [change].
  Future<Uint8List> tampered(String change) async {
    final entries = unzip(await export());
    final copy = File('${dir.path}/tampered.sqlite')
      ..writeAsBytesSync(entries[databaseEntry]!);
    sqlite3.open(copy.path)
      ..execute(change)
      ..close();
    return zip({...entries, databaseEntry: copy.readAsBytesSync()});
  }

  test('T1-13 the app version matches pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(
        RegExp('^version: ${RegExp.escape(appVersion)}\r?\$', multiLine: true),
      ),
    );
  });

  test('T1-13 round trip, seen by every open connection', () async {
    final photo = File('${dir.path}/media/foto/a1.jpg')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    final job = open();
    final before = await rows(db);
    final bytes = await export();
    expect(unzip(bytes).keys, {
      manifestEntry,
      databaseEntry,
      'media/foto/a1.jpg',
    });
    expect(jsonDecode(utf8.decode(unzip(bytes)[manifestEntry]!)), {
      'format': 'sobatbebek-backup',
      'format_version': 1,
      'schema_version': 10,
      'app_version': appVersion,
      'created_at': '2026-03-10T03:00:00.000Z',
    });

    await moveOn();
    photo.deleteSync();
    expect(await job.cohortDao.all(), hasLength(2));
    final prepared = await prepare(bytes);
    expect(
      (prepared.farmName, prepared.cohorts, prepared.records),
      ('Uji', 1, 1),
    );
    await prepared.apply(db);

    expect(await rows(db), before);
    expect(await rows(job), before);
    expect(photo.readAsBytesSync(), [1, 2, 3]);
    // Both go on working, with the constraints and triggers in place.
    await store.saveDay(cohort, today, values(eggsWhole: 50));
    expect(await job.dailyRecordDao.all(), hasLength(2));
    await expectLater(
      job.customStatement('DELETE FROM audit_log'),
      throwsA(predicate((e) => '$e'.contains('append-only'))),
    );
    final check = await db.customSelect('PRAGMA integrity_check').getSingle();
    expect(check.data.values.single, 'ok');
  });

  test('T1-13 restores onto a phone without a farm', () async {
    final bytes = await export();
    final before = await rows(db);
    final fresh = AppDatabase(
      NativeDatabase(File('${dir.path}/new.sqlite'), setup: shareDatabaseFile),
      clock: const FixedClock(),
    );
    addTearDown(fresh.close);
    expect(await fresh.farmDao.current(), isNull);

    final prepared = await prepareRestore(
      bytes,
      live: fresh,
      params: diskParams(),
      blocklist: diskBlocklist(),
      appVersion: appVersion,
    );
    await prepared.apply(fresh);

    expect(await rows(fresh), before);
  });

  test('T1-13 an encrypted backup needs its passphrase', () async {
    final before = await rows(db);
    final bytes = await export(passphrase: 'rahasia-uji-123');
    expect(isEncrypted(bytes), isTrue);
    final text = latin1.decode(bytes);
    for (final clear in ['SQLite format', 'manifest.json', 'rahasia-uji']) {
      expect(text, isNot(contains(clear)));
    }
    // A new salt and nonce every time.
    expect(await export(passphrase: 'rahasia-uji-123'), isNot(bytes));
    await moveOn();
    final changed = await rows(db);

    Future<void> refused(
      Uint8List input,
      String? passphrase,
      BackupProblem problem,
    ) async {
      await expectLater(
        prepare(input, passphrase: passphrase),
        throwsA(
          isA<BackupException>().having((e) => e.problem, 'problem', problem),
        ),
      );
      expect(await rows(db), changed);
    }

    await refused(bytes, null, BackupProblem.needsPassphrase);
    await refused(bytes, 'rahasia-uji-124', BackupProblem.wrongPassphrase);
    for (final at in [10, bytes.length ~/ 2, bytes.length - 1]) {
      final broken = Uint8List.fromList(bytes)..[at] ^= 1;
      await refused(broken, 'rahasia-uji-123', BackupProblem.wrongPassphrase);
    }
    await refused(bytes.sublist(0, 20), 'x', BackupProblem.damaged);

    await (await prepare(bytes, passphrase: 'rahasia-uji-123')).apply(db);
    expect(await rows(db), before);
  });

  test('T1-13 a schema v1 backup is migrated and restored', () async {
    final old = File('${dir.path}/v1.sqlite');
    final oldDb = v1.DatabaseAtV1(NativeDatabase(old));
    await oldDb.customStatement(
      "INSERT INTO farm (id, farm_id, created_at, updated_at, name) VALUES "
      "('f', 'f', '2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', "
      "'Lama')",
    );
    await oldDb.close();
    final bytes = zip({
      manifestEntry: manifest(schema: 1),
      databaseEntry: old.readAsBytesSync(),
    });

    final prepared = await prepare(bytes);
    expect((prepared.farmName, prepared.cohorts), ('Lama', 0));
    await prepared.apply(db);

    final farm = (await db.farmDao.current())!;
    expect(
      (farm.name, farm.reminderMinute, farm.feedPriceRp),
      ('Lama', null, null),
    );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, 10);
    // The shipped parameters came with the check.
    expect(await db.paramSetDao.all(), isNotEmpty);
  });

  test('T1-13 D-2 a v8 backup restores, its batch without a kandang', () async {
    final old = File('${dir.path}/v8.sqlite');
    final oldDb = v8.DatabaseAtV8(NativeDatabase(old));
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    await oldDb.customStatement(
      'INSERT INTO farm (id, farm_id, created_at, updated_at, name) '
      "VALUES ('f', 'f', $at, 'Lama')",
    );
    await oldDb.customStatement(
      'INSERT INTO cohort (id, farm_id, created_at, updated_at, name, '
      'arrival_date, start_count) '
      "VALUES ('c', 'f', $at, 'Lama 1', '2026-01-01', 100)",
    );
    await oldDb.close();

    final prepared = await prepare(
      zip({
        manifestEntry: manifest(schema: 8),
        databaseEntry: old.readAsBytesSync(),
      }),
    );
    expect((prepared.farmName, prepared.cohorts), ('Lama', 1));
    await prepared.apply(db);

    final data = await RecordStore(db, farmId: 'f').cages.read();
    expect(data.cohorts['c']!.summary.live, 100);
    expect(data.cages, isEmpty);
    expect(data.placements, isEmpty);
    expect(data.moves, isEmpty);
  });

  test('T1-13 P-07 a v9 backup restores with the guides on', () async {
    final old = File('${dir.path}/v9.sqlite');
    final oldDb = v9.DatabaseAtV9(NativeDatabase(old));
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    await oldDb.customStatement(
      'INSERT INTO farm (id, farm_id, created_at, updated_at, name) '
      "VALUES ('f', 'f', $at, 'Lama')",
    );
    await oldDb.customStatement(
      'INSERT INTO kb_user_source (id, farm_id, created_at, updated_at, '
      "title, origin) VALUES ('s', 'f', $at, 'Catatan', 'pdf')",
    );
    await oldDb.close();

    final prepared = await prepare(
      zip({
        manifestEntry: manifest(schema: 9),
        databaseEntry: old.readAsBytesSync(),
      }),
    );
    await prepared.apply(db);

    expect((await db.farmDao.current())!.useBuiltinKb, isTrue);
    expect((await db.kbUserSourceDao.all()).single.title, 'Catatan');
  });

  test(
    'T1-13 P-07 the switch of the guides and a Word document come back',
    () async {
      final farm = (await db.farmDao.current())!;
      await db.farmDao.edit(
        farm.id,
        const FarmsCompanion(useBuiltinKb: Value(false)),
      );
      await LibraryStore(db, farmId: farm.id).add(
        (title: 'Modul', publisher: null, year: null),
        KbOrigin.docx,
        const [],
      );
      final bytes = await export();
      await db.farmDao.edit(
        farm.id,
        const FarmsCompanion(useBuiltinKb: Value(true)),
      );

      await (await prepare(bytes)).apply(db);

      expect((await db.farmDao.current())!.useBuiltinKb, isFalse);
      expect((await db.kbUserSourceDao.all()).single.origin, KbOrigin.docx);
    },
  );

  test('T1-13 D-2 kandang, placements and moves come back', () async {
    await store.cages.place(cohort, [
      (
        cageId: null,
        create: (
          name: 'Petak 1',
          capacity: 120,
          areaM2: null,
          type: null,
          note: '',
        ),
        birds: 100,
      ),
    ], date: today);
    final before = await rows(db);
    final bytes = await export();
    await store.cages.vacate(cohort);
    expect(await rows(db), isNot(before));

    await (await prepare(bytes)).apply(db);

    expect(await rows(db), before);
  });

  test(
    'T1-13 D-2 a stay in a deleted kandang or closed batch is refused',
    () async {
      await store.cages.place(cohort, [
        (
          cageId: null,
          create: (
            name: 'Petak 1',
            capacity: 120,
            areaM2: null,
            type: null,
            note: null,
          ),
          birds: 100,
        ),
      ], date: today);
      for (final change in [
        'UPDATE kandang SET deleted_at = updated_at',
        'UPDATE cohort SET closed_at = updated_at',
        'UPDATE cohort SET deleted_at = updated_at',
      ]) {
        await expectLater(
          prepare(await tampered(change)),
          throwsA(
            isA<BackupException>().having(
              (e) => e.problem,
              'problem',
              BackupProblem.damaged,
            ),
          ),
          reason: change,
        );
      }
    },
  );

  test("M4 the farmer's documents are restored, indexed and scanned", () async {
    final source = await db.kbUserSourceDao.add(
      RawValuesInsertable({
        'farm_id': Variable(store.farmId),
        'title': const Variable('Catatan karangan'),
        'origin': Variable(KbOrigin.text.code),
      }),
    );
    var ordinal = 0;
    Future<String> chunk(
      String text, {
      String title = 'Catatan karangan',
      String heading = '',
      String synonyms = '',
      String topics = '',
    }) => db.kbUserChunkDao.add(
      RawValuesInsertable({
        'farm_id': Variable(store.farmId),
        'source_id': Variable(source),
        'ordinal': Variable(++ordinal),
        'title': Variable(title),
        'heading': Variable(heading),
        'text': Variable(text),
        'topics': Variable(topics),
        'synonyms': Variable(synonyms),
        'hash': Variable('h$ordinal'),
        'embedding': Variable(Uint8List(8)),
        'embed_model': const Variable('model-uji'),
        'excluded_from_answers': const Variable(false),
      }),
    );
    final gone = await chunk('lantai lama');
    final clean = await chunk('lantai kandang kering');
    // A file may claim that anything passed the scan.
    final planted = [
      await chunk('lantai ${blockedWord()}'),
      await chunk('lantai satu', title: 'Judul\n${blockedWord()}'),
      await chunk('lantai dua', synonyms: blockedWord()),
      await chunk('lantai tiga', topics: blockedWord()),
    ];
    // Blocked only across the cut of a split section, under its heading.
    final unit = unitOnlyAfterNumber(diskBlocklist());
    final halves = [
      await chunk('Takaran\nlantai diberi 5', heading: 'Takaran'),
      await chunk('Takaran\n$unit lantai', heading: 'Takaran'),
    ];
    // A gap in the row ids, which the copy and the restore must keep.
    await db.customStatement('DELETE FROM kb_user_chunk WHERE id = ?', [gone]);
    const before = '2026-01-01T00:00:00.000Z';
    await db.customStatement('UPDATE kb_user_chunk SET updated_at = ?', [
      before,
    ]);
    Future<Map<String, int>> rids() async => {
      for (final c in await db.kbUserChunkDao.all()) c.id: c.rid,
    };
    final placed = await rids();
    final bytes = await export();
    await db.customStatement('DELETE FROM kb_user_chunk');
    await (await prepare(bytes)).apply(db);

    expect(await rids(), placed);
    final chunks = {for (final c in await db.kbUserChunkDao.all()) c.id: c};
    final kept = chunks[clean]!;
    expect(kept.excludedFromAnswers, isFalse);
    expect(kept.embedding, hasLength(8));
    expect(kept.updatedAt.toUtc(), DateTime.parse(before));
    for (final id in [...planted, ...halves]) {
      final refused = chunks[id]!;
      expect(
        (refused.excludedFromAnswers, refused.embedding, refused.embedModel),
        (true, null, null),
        reason: refused.body,
      );
      expect(refused.updatedAt.toUtc(), const FixedClock().nowUtc());
    }
    final indexed = await db
        .customSelect(
          'SELECT c.id FROM kb_user_fts JOIN kb_user_chunk c '
          'ON c.rid = kb_user_fts.rowid '
          "WHERE kb_user_fts MATCH 'lantai'",
        )
        .get();
    expect(indexed.map((r) => r.read<String>('id')), [clean]);
  });

  test('T1-13 no secure-storage value or key is in the archive', () async {
    const secret = 'TEST-ONLY-SECURE-STORAGE-VALUE';
    // Where Android keeps secure storage, and stray files beside the database.
    for (final path in [
      'shared_prefs/FlutterSecureStorage.xml',
      'FlutterSecureStorage',
      'api_key.txt',
    ]) {
      File('${dir.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(secret);
    }

    final entries = unzip(await export());

    expect(entries.keys, {manifestEntry, databaseEntry});
    for (final bytes in entries.values) {
      expect(latin1.decode(bytes), isNot(contains(secret)));
    }
  });

  QuotaGuard quotaGuard() =>
      QuotaGuard(db, params: shippedLlmParams(), paramVersion: 1);

  test(
    'O-06 no key in a backup, and its quota counts are not restored',
    () async {
      const key = 'TEST-ONLY-KEY-VALUE-12345';
      FlutterSecureStorage.setMockInitialValues({apiKeyName: key});
      final guard = quotaGuard();
      final reply = await appLlm(
        guard,
        adapter: FakeAdapter([answer(429, fixture('error_429'))]),
      ).generateJson(instruction: 'i', input: 't', schema: const {});
      expect(reply, isA<Err<Object?>>());

      final bytes = await export();
      for (final entry in unzip(bytes).values) {
        expect(latin1.decode(entry), isNot(contains(key)));
      }

      // Counts a file claims are dropped, here a model far past its budget, and
      // this phone's counts of today stay as they are now.
      final forged = await tampered('UPDATE llm_usage SET calls = 999999');
      final flash = shippedLlmParams().flashModel;
      await guard.reserve(flash, request: 'r');
      // An earlier day is not kept.
      await db.customStatement(
        'INSERT INTO llm_usage (id, farm_id, created_at, updated_at, '
        'pacific_date, model, calls) SELECT ?, id, created_at, updated_at, '
        "'2026-03-01', 'm', 3 FROM farm",
        [db.ids.next()],
      );
      final today = await guard.today();
      await (await prepare(forged)).apply(db);

      expect(await db.llmUsageDao.all(), unorderedEquals(today));
      expect(today.map((r) => (r.calls, r.errors429)).toSet(), {
        (1, 1),
        (1, 0),
      });
      // The entries that came with the file; the one made after it is gone.
      expect(await db.auditLogDao.ofKind(llmSendKind), hasLength(1));
      expect(await db.auditLogDao.ofKind(llmCallKind), hasLength(1));
    },
  );

  test('O-06 counts and the guard follow a restore of another farm', () async {
    final otherDir = Directory('${dir.path}/other')..createSync();
    final other = AppDatabase(
      NativeDatabase(File('${otherDir.path}/sobat_bebek.sqlite')),
      clock: const FixedClock(),
    );
    addTearDown(other.close);
    final otherFarm = (await newFarm(other, diskParams())).farmId;
    final backup = await exportBackup(other, appVersion: appVersion);

    final guard = quotaGuard();
    final lite = shippedLlmParams().flashLiteModel;
    await guard.reserve(lite, request: 'r');
    await (await prepare(backup)).apply(db);

    expect((await db.farmDao.current())!.id, otherFarm);
    final kept = (await guard.today()).single;
    expect((kept.farmId, kept.model, kept.calls), (otherFarm, lite, 1));
    // The same guard goes on counting.
    expect(await guard.reserve(lite, request: 'r'), isNotNull);
    await guard.record(payload: 'p', model: lite, day: kept.pacificDate);
    expect((await guard.today()).single.calls, 2);
  });

  group('T1-13 a refused file leaves the data as it was', () {
    Future<void> refused(
      Future<Uint8List> Function() make,
      BackupProblem problem, {
      List<ParamFile>? params,
    }) async {
      final input = await make();
      await moveOn();
      final before = await rows(db);
      final files = dir.listSync(recursive: true).map((e) => e.path).toSet();
      await expectLater(
        prepare(input, params: params),
        throwsA(
          isA<BackupException>().having((e) => e.problem, 'problem', problem),
        ),
      );
      expect(await rows(db), before);
      expect(dir.listSync(recursive: true).map((e) => e.path).toSet(), files);
    }

    Future<Uint8List> with_(Map<String, List<int>> change) async =>
        zip({...unzip(await export()), ...change});

    final cases = <String, (Future<Uint8List> Function(), BackupProblem)>{
      'not a zip': (
        () async => Uint8List.fromList(utf8.encode('tanggal,mati')),
        BackupProblem.notBackup,
      ),
      'an empty file': (() async => Uint8List(0), BackupProblem.notBackup),
      'another zip': (
        () async => zip({
          databaseEntry: [1],
        }),
        BackupProblem.notBackup,
      ),
      'another format': (
        () => with_({manifestEntry: manifest(kind: 'lain')}),
        BackupProblem.notBackup,
      ),
      'a cut-off file': (
        () async {
          final good = await export();
          return good.sublist(0, good.length ~/ 2);
        },
        BackupProblem.damaged,
      ),
      'a flipped byte': (
        () async => (await export())..[200] ^= 0xff,
        BackupProblem.damaged,
      ),
      'a newer schema': (
        () => with_({manifestEntry: manifest(schema: 11)}),
        BackupProblem.newer,
      ),
      'a newer format': (
        () => with_({manifestEntry: manifest(format: 2)}),
        BackupProblem.newer,
      ),
      'a manifest at odds with its database': (
        () => with_({manifestEntry: manifest(schema: 1)}),
        BackupProblem.damaged,
      ),
      'a path out of the folder': (
        () => with_({
          '../di-luar.txt': [1],
        }),
        BackupProblem.damaged,
      ),
      'a media path out of the folder': (
        () => with_({
          'media/../../di-luar.txt': [1],
        }),
        BackupProblem.damaged,
      ),
      'an absolute path': (
        () => with_({
          '/media/a': [1],
        }),
        BackupProblem.damaged,
      ),
      'a database that is not one': (
        () => with_({databaseEntry: utf8.encode('x' * 8192)}),
        BackupProblem.damaged,
      ),
      'an empty database': (
        () => with_({databaseEntry: const []}),
        BackupProblem.damaged,
      ),
      'a missing table': (
        () => tampered('DROP TABLE weather_daily'),
        BackupProblem.damaged,
      ),
      'a view in place of a table': (
        () => tampered(
          'DROP TABLE weather_daily; '
          'CREATE VIEW weather_daily AS SELECT * FROM farm',
        ),
        BackupProblem.damaged,
      ),
      'a row without its cohort': (
        () => tampered("UPDATE daily_record SET cohort_id = 'tidak-ada'"),
        BackupProblem.damaged,
      ),
      'no farm': (
        () =>
            tampered("UPDATE farm SET deleted_at = '2026-03-10T00:00:00.000Z'"),
        BackupProblem.damaged,
      ),
      'a virtual table in place of a table': (
        () => tampered(
          'DROP TABLE weather_daily; '
          'CREATE VIRTUAL TABLE weather_daily USING fts5(id, farm_id, '
          'created_at, updated_at, deleted_at, date, t_max, rain_mm, rh_mean, '
          'source, fetched_at)',
        ),
        BackupProblem.damaged,
      ),
      'a parameter version made by hand': (
        () => tampered("UPDATE param_set SET changed_by = 'orang'"),
        BackupProblem.damaged,
      ),
      'a parameter version that was never shipped': (
        () => tampered(_unshipped),
        BackupProblem.damaged,
      ),
      'an alert entry the daily run cannot read': (
        () => tampered(_entry('early_warning', 'tanpa-garis-miring')),
        BackupProblem.damaged,
      ),
      'a reminder entry the job cannot read': (
        () => tampered(_entry('evening_reminder', 'kemarin')),
        BackupProblem.damaged,
      ),
      'a restore entry the job cannot read': (
        () => tampered(_entry('backup_restore', 'kemarin')),
        BackupProblem.damaged,
      ),
      'a curve the daily run cannot read': (
        () => tampered("UPDATE breed_profile SET curve_json = '[]'"),
        BackupProblem.damaged,
      ),
      'day flags the day screen cannot read': (
        () => tampered("UPDATE daily_record SET flags = '{'"),
        BackupProblem.damaged,
      ),
      'event details the cohort screen cannot read': (
        () => tampered(
          'INSERT INTO event (id, farm_id, created_at, updated_at, cohort_id, '
          'date, type, details_json) SELECT id, farm_id, created_at, '
          "updated_at, id, '2026-03-02', 'other', '[1]' FROM cohort",
        ),
        BackupProblem.damaged,
      ),
      'a date the app cannot read': (
        () => tampered("UPDATE cohort SET created_at = 'kemarin'"),
        BackupProblem.damaged,
      ),
    };

    for (final MapEntry(key: name, value: (make, problem)) in cases.entries) {
      test(name, () => refused(make, problem));
    }

    /// Rewrites the declared size of the database in the central directory.
    Future<Uint8List> declaring(int size) async {
      final bytes = await export();
      final data = ByteData.sublistView(bytes);
      for (var i = 0; i < bytes.length - 46; i++) {
        if (data.getUint32(i, Endian.little) == 0x02014b50 &&
            latin1.decode(bytes.sublist(i + 46, i + 46 + 4)) == 'data') {
          data.setUint32(i + 24, size, Endian.little);
          return bytes;
        }
      }
      throw StateError('no database entry');
    }

    test(
      'a size over the limit',
      () => refused(() => declaring(maxContentBytes + 1), BackupProblem.tooBig),
    );
    test(
      'more data than declared',
      () => refused(() => declaring(100), BackupProblem.damaged),
    );
    test('R1 R4 an action catalog with blocked wording', () async {
      // actions_v1 as a version 2 that both the backup and this app carry, so
      // that only the blocklist can refuse it. The word comes from the list
      // itself (hard rule 3).
      final v1 = diskParams().firstWhere((p) => p.kind == ParamKind.actions);
      Future<void> restoring(String word, {required bool accepted}) async {
        final text = jsonEncode({
          ...jsonDecode(v1.text.replaceFirst('peneduh', word))
              as Map<String, dynamic>,
          'version': 2,
        });
        Future<Uint8List> make() => tampered(
          'INSERT INTO param_set (id, farm_id, created_at, updated_at, kind, '
          'version, json, active, changed_by) SELECT id || 8, farm_id, '
          "created_at, updated_at, kind, 2, '${text.replaceAll("'", "''")}', "
          "0, changed_by FROM param_set WHERE kind = 'actions'",
        );
        final params = [
          ...diskParams(),
          (kind: ParamKind.actions, version: 2, text: text),
        ];
        if (accepted) {
          await prepare(await make(), params: params);
        } else {
          await refused(make, BackupProblem.damaged, params: params);
        }
      }

      await restoring('naungan', accepted: true);
      await restoring(blockedWord(), accepted: false);
    });

    test(
      'a shipped parameter file that differs',
      () => refused(
        export,
        BackupProblem.damaged,
        params: [
          for (final p in diskParams())
            (kind: p.kind, version: p.version, text: _changed(p.text)),
        ],
      ),
    );
  });

  test('T1-13 an unreadable file from a newer app says so', () async {
    Uint8List from(String app, Uint8List good) =>
        zip({...unzip(good), manifestEntry: manifest(app: app)});
    final unshipped = await tampered(_unshipped);
    for (final (app, problem) in [
      ('1.0.0+2', BackupProblem.newer),
      ('1.10.0+1', BackupProblem.newer),
      ('0.9.0+9', BackupProblem.damaged),
      ('entah', BackupProblem.damaged),
    ]) {
      await expectLater(
        prepare(from(app, unshipped)),
        throwsA(
          isA<BackupException>().having((e) => e.problem, 'problem', problem),
        ),
      );
    }
    // One that reads well is restored, whatever its app version.
    await (await prepare(from('9.0.0+1', await export()))).apply(db);
  });

  test(
    'T1-13 the replaced data is kept in one slot, never backed up',
    () async {
      final bytes = await export();
      await moveOn();
      final slot = File('${dir.path}/$preRestoreName');
      int kept() {
        final copy = sqlite3.open(slot.path);
        try {
          return copy.select('SELECT id FROM cohort').length;
        } finally {
          copy.close();
        }
      }

      await (await prepare(bytes)).apply(db);
      expect(kept(), 2);
      await (await prepare(bytes)).apply(db);
      expect(kept(), 1);
      expect(unzip(await export()).keys, {manifestEntry, databaseEntry});
      expect(
        dir.listSync().where((e) => e.path.contains('pre-restore')),
        hasLength(1),
      );
    },
  );

  test('T1-13 D-07 a restore counts as backed up when the file was', () async {
    final clock = MovingClock();
    final phone = AppDatabase(
      NativeDatabase(File('${dir.path}/phone.sqlite')),
      clock: clock,
    );
    addTearDown(phone.close);
    final records = await newFarm(phone, diskParams());
    await newCohort(records);
    void goTo(int days) => clock.now = DateTime.utc(2026, 3, 10 + days, 11);
    goTo(10);
    final bytes = await exportBackup(phone, appVersion: appVersion);
    final prepared = await prepareRestore(
      bytes,
      live: phone,
      params: diskParams(),
      blocklist: diskBlocklist(),
      appVersion: appVersion,
    );
    await prepared.apply(phone);

    final entry = (await phone.auditLogDao.ofKind(backupRestoreKind)).single;
    expect(entry.refId, '2026-03-20T11:00:00.000Z');
    Future<int> nagged() async {
      var count = 0;
      await sendReminders(
        phone,
        farmId: records.farmId,
        notify: (r) async {
          if (r is BackupReminder) count++;
          return true;
        },
      );
      return count;
    }

    expect(await nagged(), 0);
    goTo(17);
    expect(await nagged(), 1);
  });

  group('M-03 T1-13 messages', () {
    const facts =
        '{"intent":"other","symptoms":[],"red_flags":[],"cohort":null,'
        '"since_days":null,"recent_changes":[]}';

    setUp(() async {
      final message = await db.messageDao.add(
        MessagesCompanion(
          farmId: Value(store.farmId),
          role: const Value(MessageRole.farmer),
          body: const Value('Telur turun'),
        ),
      );
      await db.extractionDao.add(
        ExtractionRowsCompanion(
          farmId: Value(store.farmId),
          messageId: Value(message),
          json: const Value(facts),
          valid: const Value(true),
        ),
      );
    });

    test('round trip', () async {
      final bytes = await export();
      final before = await rows(db);
      await moveOn();
      await (await prepare(bytes)).apply(db);
      expect(await rows(db), before);
    });

    for (final MapEntry(key: name, value: change) in {
      'facts of another shape': "UPDATE extraction SET json = '{}'",
      'facts that are not JSON': "UPDATE extraction SET json = 'x'",
      'an unknown role': "UPDATE message SET role = 'x'",
      'facts of no message': "UPDATE extraction SET message_id = 'none'",
    }.entries) {
      test('refuses $name', () async {
        final bytes = await tampered(change);
        await expectLater(prepare(bytes), throwsA(isA<BackupException>()));
      });
    }

    test(
      'keeps the farmer\'s words and facts, but not a blocked name',
      () async {
        final word = blockedWord();
        final bytes = await tampered(
          "UPDATE message SET text = '$word', llm_model = 'A B'; "
          "UPDATE extraction SET json = replace(json, '\"cohort\":null', "
          "'\"cohort\":\"$word\"')",
        );
        await (await prepare(bytes)).apply(db);
        final message = (await db.messageDao.all()).single;
        expect((message.body, message.llmModel), (word, null));
        final row = (await db.extractionDao.all()).single;
        expect(row.valid, isTrue);
        expect(jsonDecode(row.json!), jsonDecode(facts));
      },
    );

    test('O-02 shows no reply of the app that a file holds', () async {
      final bytes = await tampered(
        "UPDATE message SET role = 'app', text = 'Telur turun'",
      );
      await (await prepare(bytes)).apply(db);
      final message = (await db.messageDao.all()).single;
      expect((message.role, message.body), (MessageRole.app, null));
    });

    test('R4 O-02 a hold comes back in force', () async {
      final bytes = await tampered(
        "UPDATE message SET role = 'vet', text = NULL, "
        "held_signs = '[\"nerve\"]'",
      );
      await (await prepare(bytes)).apply(db);
      final message = (await db.messageDao.all()).single;
      expect((message.heldSigns, message.releasedAt), ('["nerve"]', null));
    });

    for (final (name, change) in [
      ('flags that are none', "role = 'vet', held_signs = '[]'"),
      ('an unknown flag', "role = 'vet', held_signs = '[\"x\"]'"),
      ('a hold of a farmer message', "held_signs = '[\"nerve\"]'"),
      ('a hold of no cohort', "role = 'vet', cohort_id = 'none'"),
    ]) {
      test('R4 O-02 refuses $name', () async {
        final bytes = await tampered('UPDATE message SET $change');
        await expectLater(prepare(bytes), throwsA(isA<BackupException>()));
      });
    }

    test('clears a message longer than the app writes', () async {
      final bytes = await tampered(
        "UPDATE message SET text = '${'a' * (maxMessageRunes + 1)}'",
      );
      await (await prepare(bytes)).apply(db);
      expect((await db.messageDao.all()).single.body, isNull);
    });

    test('a v5 backup restores with no messages', () async {
      final bytes = await tampered(
        'DROP TABLE extraction; DROP TABLE message; PRAGMA user_version = 5',
      );
      final old = zip({...unzip(bytes), manifestEntry: manifest(schema: 5)});
      await (await prepare(old)).apply(db);
      expect(await db.messageDao.all(), isEmpty);
    });
  });

  group('R3 T1-13 cases', () {
    late Uint8List good;

    /// A second cohort whose production drops today, with 5 deaths: a referred
    /// case, and a first one with a ranked case.
    setUp(() async {
      await ParamStore(
        db,
        farmId: store.farmId,
        blocklist: diskBlocklist(),
      ).sync(caseParams());
      await db.farmDao.edit(
        store.farmId,
        const FarmsCompanion(eggPriceRp: Value(2000)),
      );
      for (final deaths in [0, 5]) {
        final id = await store.createCohort(
          name: 'Turun $deaths',
          breedId: 'placeholder',
          arrivalDate: DateTime.utc(2026, 2, 22),
          ageAtArrivalWk: 30,
          startCount: 100,
        );
        for (var d = 0; d <= 16; d++) {
          await store.saveDay(
            id,
            DateTime.utc(2026, 2, 22 + d),
            values(
              eggsWhole: d < 16 ? 70 : 10,
              eggsCracked: 0,
              deaths: d == 16 ? deaths : 0,
            ),
          );
        }
      }
      await DailyRunner(
        db,
        farmId: store.farmId,
        blocklist: diskBlocklist(),
        notify: (_) async => false,
      ).run();
      expect(await db.caseDao.all(), hasLength(2));
      expect(await db.referralDao.all(), hasLength(1));
      good = await export();
    });

    test('round trip, with the cases as they were', () async {
      final before = await rows(db);
      await moveOn();
      await (await prepare(good, params: caseParams())).apply(db);
      expect(await rows(db), before);
    });

    test(
      'R2 a v3 backup with cases still restores beside new params',
      () async {
        final before = (await db.caseDao.all()).map((c) => c.posteriorJson);
        final expected = before.toList();
        final bytes = await tampered(
          'ALTER TABLE farm DROP COLUMN feed_price_rp; PRAGMA user_version = 3',
        );
        final old = zip({...unzip(bytes), manifestEntry: manifest(schema: 3)});
        await (await prepare(old, params: fedCaseParams())).apply(db);
        expect((await db.farmDao.current())!.feedPriceRp, isNull);
        expect((await db.caseDao.all()).map((c) => c.posteriorJson), expected);
      },
    );

    /// Answers "don't know" until the ranked case is a recommendation, which
    /// alone takes a decision (O-05), then exports again.
    Future<void> settle() async {
      final cases = CaseService(
        db,
        farmId: store.farmId,
        blocklist: diskBlocklist(),
      );
      for (final c in await db.caseDao.all()) {
        var row = c;
        while (row.status == CaseStatus.asked) {
          await cases.answer(
            row.id,
            assessmentFromJson(jsonDecode(row.posteriorJson!)).question!,
            QuestionAnswer.unknown,
          );
          row = (await db.caseDao.byId(row.id))!;
        }
      }
      good = await export();
    }

    const now = "'2026-03-10T03:00:00.000Z'";
    String decision(String reason) =>
        'INSERT INTO decision (id, farm_id, created_at, updated_at, case_id, '
        'choice, reason, decided_at) SELECT id || 1, farm_id, $now, $now, id, '
        "'reject', '$reason', $now FROM cases WHERE status = 'recommended' "
        'LIMIT 1';

    final changes = <String, String Function()>{
      'another action': () =>
          "UPDATE recommendation SET action_id = 'a5' WHERE rank = 1",
      'other plan words': () =>
          "UPDATE recommendation SET plan_json = replace(plan_json, 'Turun', "
          "'${blockedWord()}')",
      'a referral removed': () => 'DELETE FROM referral',
      'a referral turned into advice': () =>
          "UPDATE cases SET status = 'recommended' WHERE status = 'referred'",
      'a result that does not replay': () =>
          "UPDATE cases SET posterior_json = replace(posterior_json, "
          "'\"c1\":', '\"c1\":1')",
      'a version that does not exist': () =>
          "UPDATE cases SET param_version = 'bn:9,actions:1,plan:1'",
      'blocked words in the evidence': () =>
          "UPDATE cases SET evidence_json = replace(evidence_json, 'turun', "
          "'${blockedWord()}')",
      'a case closed without a checked decision': () =>
          "UPDATE cases SET status = 'closed'",
      'a result from a newer engine': () =>
          'DROP TRIGGER case_revision_no_update; '
          'UPDATE cases SET engine_version = 2; '
          'UPDATE case_revision SET engine_version = 2',
      'a history that differs from the case': () =>
          'DROP TRIGGER case_revision_no_update; '
          "UPDATE case_revision SET param_version = 'bn:2,actions:1,plan:1'",
      'a history removed': () =>
          'DROP TRIGGER case_revision_no_delete; DELETE FROM case_revision',
      for (final (what, name) in [
        ('a sentence', 'Turun. '),
        ('too long', 'Turun ${'x' * 30} '),
      ])
        'a cohort name in the inputs with $what': () =>
            'DROP TRIGGER case_revision_no_update; '
            "UPDATE cases SET inputs_json = replace(inputs_json, 'Turun ', "
            "'$name'); "
            'UPDATE case_revision SET inputs_json = '
            "replace(inputs_json, 'Turun ', '$name'); "
            'UPDATE recommendation SET plan_json = '
            "replace(plan_json, 'Turun ', '$name')",
      'advice of a deleted case': () => 'UPDATE cases SET deleted_at = $now',
    };
    for (final MapEntry(key: name, value: change) in changes.entries) {
      test('refused: $name', () async {
        final bad = await tampered(change());
        await expectLater(
          prepare(bad, params: caseParams()),
          throwsA(
            isA<BackupException>().having(
              (e) => e.problem,
              'problem',
              BackupProblem.damaged,
            ),
          ),
        );
      });
    }

    test('a referral file named by the backup is forgotten', () async {
      final bytes = await tampered(
        "UPDATE referral SET pdf_path = '../x.pdf', shared_at = $now",
      );
      await (await prepare(bytes, params: caseParams())).apply(db);
      final referral = (await db.referralDao.all()).single;
      expect((referral.pdfPath, referral.sharedAt), (null, null));
    });

    for (final (what, reason) in [
      ('blocked', blockedWord()),
      ('lookalike', 'belum \u0430da'),
    ]) {
      test('a $what decision reason is cleared, the rest restored', () async {
        await settle();
        final bytes = await tampered(decision(reason));
        await (await prepare(bytes, params: caseParams())).apply(db);
        final kept = (await db.decisionDao.all()).single;
        expect((kept.reason, kept.choice), (null, DecisionChoice.reject));
      });
    }

    test('a harmless decision reason is kept', () async {
      await settle();
      final bytes = await tampered(decision('belum sempat'));
      await (await prepare(bytes, params: caseParams())).apply(db);
      expect((await db.decisionDao.all()).single.reason, 'belum sempat');
    });
  });

  group('K-03 T1-13 versions edited on the phone', () {
    const kind = ParamKind.thresholds;
    late Uint8List good;

    setUp(() async {
      final params = ParamStore(
        db,
        farmId: store.farmId,
        blocklist: diskBlocklist(),
      );
      await params.saveEdited(kind, {
        'curve.turun_points': 5,
      }, from: (await params.activeRow(kind))!.id);
      good = await export();
    });

    test('survive a restore', () async {
      final before = await rows(db);
      await moveOn();
      await (await prepare(good)).apply(db);
      expect(await rows(db), before);
    });

    test('are set aside beside a newer shipped version', () async {
      final v1 = diskParams().firstWhere((p) => p.kind == kind);
      final newer = jsonEncode({
        ...jsonDecode(v1.text) as Map<String, dynamic>,
        'version': 2,
      });
      await (await prepare(
        good,
        params: [...diskParams(), (kind: kind, version: 2, text: newer)],
      )).apply(db);
      final params = ParamStore(db, farmId: store.farmId);
      expect((await params.activeRow(kind))!.version, 2);
      expect(await params.version(kind, 1001), isNotNull);
    });

    const edited = "WHERE kind = 'thresholds' AND version = 1001";
    String replace(String from, String to) =>
        "UPDATE param_set SET json = replace(json, '$from', '$to') $edited";
    for (final (what, change) in [
      ('a looser limit', replace('"turun_points":5', '"turun_points":60')),
      (
        'a number out of range',
        replace('"turun_points":5', '"turun_points":-5'),
      ),
      (
        'another number changed',
        replace('"waspada_points":3', '"waspada_points":1'),
      ),
      ('other text', replace('Starting values', 'Other values')),
      ('no base', "UPDATE param_set SET note = NULL $edited"),
      ('a base never shipped', "UPDATE param_set SET note = 'base:9' $edited"),
      ('a shipped number', 'UPDATE param_set SET version = 7 $edited'),
      (
        'a deleted edit',
        "UPDATE param_set SET active = 0, deleted_at = '2026-03-10T00:00:00.000Z' "
            '$edited',
      ),
      (
        'a deleted shipped version',
        "UPDATE param_set SET active = 0, deleted_at = '2026-03-10T00:00:00.000Z' "
            "WHERE kind = 'thresholds' AND version = 1",
      ),
      (
        'edited referral limits',
        'INSERT INTO param_set (id, farm_id, created_at, updated_at, kind, '
            'version, json, active, changed_by, note) SELECT id || 7, farm_id, '
            "created_at, updated_at, kind, 1001, replace(json, '\"version\":1', "
            "'\"version\":1001'), 0, 'user', 'base:1' FROM param_set "
            "WHERE kind = 'actions'",
      ),
    ]) {
      test('refused: $what', () async {
        final bad = await tampered('DROP TRIGGER param_set_immutable; $change');
        await expectLater(
          prepare(bad),
          throwsA(
            isA<BackupException>().having(
              (e) => e.problem,
              'problem',
              BackupProblem.damaged,
            ),
          ),
        );
      });
    }
  });

  test('T1-13 app start clears what was left behind', () async {
    for (final name in ['share_plus', 'sbbackup_a', 'sbshare_b', 'lain']) {
      File('${dir.path}/$name/x').createSync(recursive: true);
    }
    await clearBackupLeftovers([dir, Directory('${dir.path}/tidak-ada')]);
    expect(
      [
        for (final e in dir.listSync().whereType<Directory>())
          e.path.split(RegExp(r'[/\\]')).last,
      ],
      ['lain'],
    );
  });

  test('T1-13 a trigger in the file does not reach the data', () async {
    final bytes = await tampered(
      'CREATE TRIGGER jahat AFTER INSERT ON daily_record '
      'BEGIN DELETE FROM daily_record; END',
    );
    await (await prepare(bytes)).apply(db);
    await store.saveDay(cohort, today, values(eggsWhole: 50));
    expect(await db.dailyRecordDao.all(), hasLength(2));
  });

  test('T1-13 a busy database: nothing changes, no media is left', () async {
    final photo = File('${dir.path}/media/a1.jpg')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1]);
    final bytes = await export();
    photo.deleteSync();
    await moveOn();
    final before = await rows(db);
    final prepared = await prepare(bytes);
    final writer = sqlite3.open(file.path)..execute('BEGIN IMMEDIATE');

    await expectLater(
      prepared.apply(db, wait: const Duration(milliseconds: 200)),
      throwsA(anything),
    );
    writer
      ..execute('ROLLBACK')
      ..close();

    expect(await rows(db), before);
    expect(photo.existsSync(), isFalse);
    // The same restore works once the writer is done.
    await prepared.apply(db);
    expect(await db.cohortDao.all(), hasLength(1));
  });

  test('T1-13 an export counts only when the share completed', () async {
    var status = ShareResultStatus.dismissed;
    var vanish = false;
    File? shared;
    Uint8List? sent;
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => diskParams()),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        backupShareProvider.overrideWithValue((file) async {
          shared = file;
          sent = file.readAsBytesSync();
          // Cleaning up then fails, which must not fail the share.
          if (vanish) file.parent.deleteSync(recursive: true);
          return status;
        }),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(backupControllerProvider);
    Future<int> logged() async =>
        (await db.auditLogDao.ofKind(backupExportKind)).length;

    for (status in [
      ShareResultStatus.dismissed,
      ShareResultStatus.unavailable,
    ]) {
      await controller.export(null);
      expect(await logged(), 0);
    }
    status = ShareResultStatus.success;
    await controller.export(null);

    expect(await logged(), 1);
    expect(shared!.path, endsWith('sobatbebek-2026-03-10.sbbak'));
    expect(shared!.existsSync(), isFalse);
    expect(unzip(sent!).keys, {manifestEntry, databaseEntry});

    vanish = true;
    expect(await controller.export(null), ShareResultStatus.success);
    expect(await logged(), 2);
  });
}

/// Another version of a parameter kind, not shipped with this app.
const _unshipped =
    'INSERT INTO param_set (id, farm_id, created_at, updated_at, kind, '
    'version, json, active, changed_by) SELECT id || 9, farm_id, created_at, '
    'updated_at, kind, 99, json, 0, changed_by FROM param_set LIMIT 1';

String _entry(String kind, String refId) =>
    'INSERT INTO audit_log (id, farm_id, created_at, updated_at, ts, kind, '
    'ref_id, payload_hash) SELECT id, id, created_at, updated_at, created_at, '
    "'$kind', '$refId', 'x' FROM farm";

/// A shipped file with other content under the same version.
String _changed(String text) =>
    jsonEncode({...jsonDecode(text) as Map<String, dynamic>, 'uji': 1});
