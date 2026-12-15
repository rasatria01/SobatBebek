// P1 demo seed (D-04): example history for test builds. The files here are tiny
// and made up; assets/demo is local and may be empty.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/demo/demo_seed.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';

import '../../support/record_app.dart';

Map<String, List<int>> _files({String second = '11/01/2026;60;'}) => {
  'kandang_2': utf8.encode('tanggal;telur_utuh;catatan\n$second\n'),
  'kandang_1': utf8.encode(
    'tanggal;telur_utuh;catatan\n'
    '01/01/2026;50;\n'
    '09/01/2026;52;ganti merek pakan mendadak\n',
  ),
};

const _curve =
    '{"id":"uji","name":"Kurva uji","source":"made up","placeholder":false,'
    '"points":[{"age_wk":20,"hdp":10},{"age_wk":60,"hdp":50}]}';

Future<bool> _seed(
  AppDatabase db,
  Map<String, List<int>> files, {
  String? curve,
}) => seedDemo(
  db,
  data: (files: files, curve: curve),
  farmName: l10n.demoFarmName,
  params: caseParams(),
  blocklist: diskBlocklist(),
);

AppDatabase _db() {
  final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
  addTearDown(db.close);
  return db;
}

void main() {
  test('P1 demo seed: cohorts, shifted dates, prices and the event', () async {
    final db = _db();
    expect(await _seed(db, _files()), isTrue);

    final farm = (await db.farmDao.current())!;
    expect((farm.eggPriceRp, farm.feedPriceRp), (2100, 8400));
    final [first, second] = await db.cohortDao.all();
    expect((first.name, second.name), ('Kandang 1', 'Kandang 2'));
    expect((first.startCount, first.ageAtArrivalWk), (100, 25));
    // The newest row of all files is yesterday; the others moved with it.
    expect(first.arrivalDate, DateTime.utc(2026, 2, 27));
    expect(second.arrivalDate, yesterday);
    final records = await db.dailyRecordDao.forCohort(first.id);
    expect(records.map((r) => r.date), [
      DateTime.utc(2026, 2, 27),
      DateTime.utc(2026, 3, 7),
    ]);
    expect(records.first.feedKg, isNull);
    final event = (await db.eventDao.forCohort(first.id)).single;
    expect(event.type, EventType.feedChangeSudden);
    expect(event.date, DateTime.utc(2026, 3, 7));
    expect(await db.auditLogDao.ofKind(demoSeedKind), hasLength(1));

    // Only once.
    expect(await _seed(db, _files()), isFalse);
    expect(await db.cohortDao.all(), hasLength(2));
  });

  test('P1 demo seed: its curve is the breed of every cohort', () async {
    final db = _db();
    await _seed(db, _files(), curve: _curve);

    final breeds = {for (final c in await db.cohortDao.all()) c.breedProfileId};
    final row = (await db.breedProfileDao.byId(breeds.single!))!;
    expect((row.name, row.curveJson), ('Kurva uji', _curve));
  });

  test('P1 demo seed: never over a cohort that is there', () async {
    final db = _db();
    final store = await newFarm(db, caseParams());
    await newCohort(store);

    expect(await _seed(db, _files()), isFalse);
    expect(await db.cohortDao.all(), hasLength(1));
    expect((await db.farmDao.current())!.eggPriceRp, isNull);
  });

  test('P1 demo seed: a rejected file leaves nothing behind', () async {
    final db = _db();
    await expectLater(
      _seed(db, _files(second: '11/01/2026;banyak;')),
      throwsFormatException,
    );
    expect(await db.farmDao.current(), isNull);
    expect(await db.cohortDao.all(), isEmpty);

    expect(await _seed(db, _files()), isTrue);
  });

  test('P1 demo seed: no files, nothing written', () async {
    final db = _db();
    expect(await _seed(db, const {}), isFalse);
    expect(await db.farmDao.current(), isNull);
  });

  testWidgets('P1 demo seed: first launch says it holds example data', (
    tester,
  ) async {
    final db = _db();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => caseParams()),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          demoSourceProvider.overrideWith(
            (ref) async => (files: _files(), curve: null),
          ),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.demoBanner), findsOneWidget);
    expect(find.textContaining('Kandang 1'), findsWidgets);
  });
}
