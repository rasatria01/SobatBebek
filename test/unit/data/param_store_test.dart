// K-03 parameter loading and versioning (T1-07).
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/params/param_content.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../support/record_app.dart' show blockedWord, diskBlocklist;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<ParamFile> shipped;
  late AppDatabase db;
  late String farmId;
  late ParamStore store;

  setUpAll(() async => shipped = await loadParamAssets(rootBundle));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    farmId = await db.farmDao.add(const FarmsCompanion(name: Value('Farm')));
    store = ParamStore(db, farmId: farmId, blocklist: diskBlocklist());
  });

  tearDown(() => db.close());

  ParamFile file(ParamKind kind) =>
      shipped.singleWhere((f) => f.kind == kind && f.version == 1);

  /// thresholds_v1 as version [version], with another waspada limit.
  ParamFile thresholds(int version, {num waspada = 4}) {
    final json =
        jsonDecode(file(ParamKind.thresholds).text) as Map<String, dynamic>;
    json['version'] = version;
    (json['curve'] as Map)['waspada_points'] = waspada;
    return (
      kind: ParamKind.thresholds,
      version: version,
      text: jsonEncode(json),
    );
  }

  Future<double> activeWaspada() async {
    final active = (await store.active(ParamKind.thresholds))!;
    return (active.content as ThresholdsContent).curve.waspadaPoints;
  }

  Future<List<String?>> activations() async => [
    for (final e in await db.auditLogDao.entries())
      if (e.kind == paramActivateKind) e.paramVersion,
  ];

  test('K-03 the shipped files are found; the blocklist is not one', () {
    expect(shipped.map((f) => (f.kind, f.version)).toSet(), {
      (ParamKind.actions, 1),
      (ParamKind.actions, 2),
      (ParamKind.alerts, 1),
      (ParamKind.bn, 1),
      (ParamKind.bn, 2),
      (ParamKind.curves, 1),
      (ParamKind.curves, 2),
      (ParamKind.reminders, 1),
      (ParamKind.thresholds, 1),
      (ParamKind.utility, 1),
      (ParamKind.utility, 2),
      (ParamKind.weather, 1),
      (ParamKind.plan, 1),
      (ParamKind.learning, 1),
      (ParamKind.learning, 2),
      (ParamKind.llm, 1),
      (ParamKind.llm, 2),
    });
  });

  test('K-03 first run stores and activates every shipped file', () async {
    await store.sync(shipped);

    expect((await store.active(ParamKind.bn))!.content, isA<BnContent>());
    expect(
      (await store.active(ParamKind.curves))!.content,
      isA<CurvesContent>(),
    );
    expect(await activeWaspada(), 3);
    expect(
      (await store.active(ParamKind.actions))!.content,
      isA<ActionsContent>(),
    );
    expect(
      (await store.active(ParamKind.utility))!.content,
      isA<UtilityContent>(),
    );
    expect(
      await activations(),
      unorderedEquals([
        'actions:2',
        'alerts:1',
        'bn:2',
        'learning:2',
        'llm:2',
        'curves:2',
        'plan:1',
        'reminders:1',
        'thresholds:1',
        'utility:2',
        'weather:1',
      ]),
    );

    // Running again changes and logs nothing.
    final entries = await db.auditLogDao.entries();
    await store.sync(shipped);
    expect(await db.auditLogDao.entries(), entries);
    expect(await db.paramSetDao.all(), hasLength(17));
  });

  test('K-03 v2 becomes active, v1 stays loadable, both are logged', () async {
    await store.sync(shipped);
    final v1 = (await store.active(ParamKind.thresholds))!.row;

    await store.sync([...shipped, thresholds(2)]);

    expect(await activeWaspada(), 4);
    final old = (await store.version(ParamKind.thresholds, 1))!;
    expect(old.row.active, isFalse);
    expect(old.row.json, v1.json);
    expect((old.content as ThresholdsContent).curve.waspadaPoints, 3);

    final next = (await store.active(ParamKind.thresholds))!.row;
    final change = (await db.auditLogDao.entries(refId: next.id)).last;
    expect(change.kind, paramActivateKind);
    expect(change.paramVersion, 'thresholds:1>2');
    expect(
      change.payloadHash,
      sha256.convert(utf8.encode(paramChangePayload(v1, next))).toString(),
    );
  });

  test('K-03 a rollback holds until a newer file arrives', () async {
    final two = [...shipped, thresholds(2)];
    await store.sync(two);
    await store.activate(ParamKind.thresholds, 1);
    await store.sync(two);
    expect(await activeWaspada(), 3);
    expect((await activations()).last, 'thresholds:2>1');

    await store.sync([...two, thresholds(3, waspada: 5)]);
    expect(await activeWaspada(), 5);
  });

  test('K-03 a version made on the phone is not overridden', () async {
    await store.sync(shipped);
    await db.paramSetDao.add(
      ParamSetsCompanion(
        farmId: Value(farmId),
        kind: const Value(ParamKind.thresholds),
        version: const Value(2),
        json: Value(thresholds(2).text),
        changedBy: const Value('farmer'),
      ),
    );
    await store.activate(ParamKind.thresholds, 2);

    // A shipped file with the same number, then a higher one.
    await store.sync([
      ...shipped,
      thresholds(2, waspada: 5),
      thresholds(3, waspada: 5),
    ]);

    expect(await activeWaspada(), 4);
    expect(await store.version(ParamKind.thresholds, 3), isNotNull);
  });

  test('K-03 a malformed file is rejected and nothing is written', () async {
    const kind = ParamKind.thresholds;
    final good = file(kind).text;
    final bad = <String, ParamFile>{
      'not JSON': (kind: kind, version: 2, text: '{'),
      'not an object': (kind: kind, version: 2, text: '[]'),
      'another version inside': (kind: kind, version: 2, text: good),
      'a value out of range': thresholds(2, waspada: -1),
      'a missing section': (
        kind: ParamKind.bn,
        version: 3,
        text: '{"version":3}',
      ),
      'two files for one version': file(kind),
      'utility without a version': (
        kind: ParamKind.utility,
        version: 1,
        text: '{}',
      ),
    };
    for (final MapEntry(key: reason, value: f) in bad.entries) {
      await expectLater(
        store.sync([...shipped, f]),
        throwsFormatException,
        reason: reason,
      );
    }
    expect(await db.paramSetDao.all(), isEmpty);
    expect(await db.auditLogDao.entries(), isEmpty);
  });

  test('K-03 a shipped version edited in place is rejected', () async {
    await store.sync(shipped);
    final entries = await db.auditLogDao.entries();

    // Only the layout differs: not a change.
    final f = file(ParamKind.thresholds);
    await store.sync([
      (kind: f.kind, version: 1, text: jsonEncode(jsonDecode(f.text))),
    ]);
    await expectLater(
      store.sync([thresholds(1), thresholds(2)]),
      throwsFormatException,
    );

    expect(await activeWaspada(), 3);
    expect(await store.version(ParamKind.thresholds, 2), isNull);
    expect(await db.auditLogDao.entries(), entries);
  });

  /// actions_v1 as [version], with a word from the blocklist in one plan.
  ParamFile blockedActions(int version) => (
    kind: ParamKind.actions,
    version: version,
    text: jsonEncode({
      ...jsonDecode(
        file(ParamKind.actions).text.replaceFirst('peneduh', blockedWord()),
      ) as Map<String, dynamic>,
      'version': version,
    }),
  );

  test(
    'R1 R4 sync rejects a blocked action template, writing nothing',
    () async {
      await expectLater(
        store.sync([
          for (final f in shipped)
            if (f.kind != ParamKind.actions) f,
          blockedActions(1),
        ]),
        throwsFormatException,
      );
      expect(await db.paramSetDao.all(), isEmpty);

      // A later version is refused too, and the good one stays active.
      await store.sync(shipped);
      await expectLater(
        store.sync([...shipped, blockedActions(3)]),
        throwsFormatException,
      );
      expect((await store.active(ParamKind.actions))!.row.version, 2);
    },
  );

  test('R1 R4 a stored blocked catalog is not activated or loaded', () async {
    await store.sync(shipped);
    await db.paramSetDao.add(
      ParamSetsCompanion(
        farmId: Value(farmId),
        kind: const Value(ParamKind.actions),
        version: const Value(3),
        json: Value(blockedActions(3).text),
        changedBy: const Value('farmer'),
      ),
    );
    await expectLater(
      store.activate(ParamKind.actions, 3),
      throwsFormatException,
    );
    await expectLater(
      store.version(ParamKind.actions, 3),
      throwsFormatException,
    );
  });

  test('R1 R4 without a blocklist no action catalog gets in', () async {
    await expectLater(
      ParamStore(db, farmId: farmId).sync(shipped),
      throwsFormatException,
    );
    expect(await db.paramSetDao.all(), isEmpty);
  });

  test('K-03 activating a version that is not stored fails', () async {
    await expectLater(store.activate(ParamKind.bn, 9), throwsStateError);
  });

  group('K-03 versions edited on the phone', () {
    const kind = ParamKind.thresholds;
    const turun = 'curve.turun_points';

    Future<String> activeId() async => (await store.activeRow(kind))!.id;

    Future<int> edit(num value) async =>
        store.saveEdited(kind, {turun: value}, from: await activeId());

    Future<double> activeTurun() async =>
        ((await store.active(kind))!.content as ThresholdsContent)
            .curve
            .turunPoints;

    /// A later release of the app.
    Future<void> release() => store.sync([...shipped, thresholds(2)]);

    setUp(() => store.sync(shipped));

    test('editing makes the next version and keeps the old one', () async {
      final v1 = (await store.activeRow(kind))!;
      expect(await edit(5), 1001);
      expect(await activeTurun(), 5);
      expect(await edit(4.5), 1002);

      expect((await store.version(kind, 1))!.row.json, v1.json);
      final first = (await store.version(kind, 1001))!;
      expect((first.content as ThresholdsContent).curve.turunPoints, 5);
      expect(first.row.changedBy, userAuthor);
      expect(baseVersionOf((await store.activeRow(kind))!), 1);
      expect((await store.baseOf(kind, 1002))!.row.version, 1);
      expect(await store.baseOf(kind, 1), isNull);

      expect(await activations(), contains('thresholds:1001>1002'));
      final row = (await store.activeRow(kind))!;
      final entries = await db.auditLogDao.entries(refId: row.id);
      expect(entries.map((e) => e.kind), [paramAddKind, paramActivateKind]);
      expect(
        entries.last.payloadHash,
        sha256
            .convert(utf8.encode(paramChangePayload(first.row, row)))
            .toString(),
      );
      expect(
        [
          for (final c in await store.changes())
            (c.old?.version, c.next.version),
        ],
        [(1, 1001), (1001, 1002)],
      );
    });

    test('a refused edit writes nothing', () async {
      final entries = await db.auditLogDao.entries();
      final from = await activeId();
      for (final values in <Map<String, num>>[
        {turun: -1},
        {turun: 2}, // not above the waspada limit
        {turun: 8}, // later alerts
        {'curve.waspada_points': 2},
        {'curve.ewma_lambda': 0.5},
      ]) {
        await expectLater(
          store.saveEdited(kind, values, from: from),
          throwsFormatException,
          reason: '$values',
        );
      }
      await expectLater(
        store.saveEdited(kind, {turun: 5}, from: 'stale'),
        throwsStateError,
      );
      expect(await db.auditLogDao.entries(), entries);
      expect(await activeId(), from);
    });

    test('the shipped values can be taken back', () async {
      await edit(5);
      await store.activateShipped(kind);
      expect(await activeTurun(), 6);
      expect((await activations()).last, 'thresholds:1001>1');
      // The next edit does not reuse the number.
      expect(await edit(5), 1002);
    });

    test('an edit stays while its base is the newest shipped', () async {
      await edit(5);
      await store.sync(shipped);
      expect(await activeTurun(), 5);
    });

    test('a newer release takes over without a number clash', () async {
      await edit(5);
      await release();
      expect(await activeTurun(), 6);
      expect((await store.activeRow(kind))!.version, 2);
      expect((await activations()).last, 'thresholds:1001>2');
      // Kept for replay, but not to be used again.
      expect(await store.version(kind, 1001), isNotNull);
      await expectLater(store.activate(kind, 1001), throwsFormatException);
      expect(await edit(5), 1002);
      expect(baseVersionOf((await store.activeRow(kind))!), 2);
    });

    test('an edit of a deleted base is not used', () async {
      await edit(5);
      await db.customStatement('DROP TRIGGER param_set_immutable');
      await db.customStatement(
        "UPDATE param_set SET deleted_at = '2026-03-10T00:00:00.000Z' "
        "WHERE kind = 'thresholds' AND version = 1",
      );
      await expectLater(store.baseOf(kind, 1001), throwsStateError);
    });

    test('no shipped file may take a number of the phone', () async {
      await expectLater(
        store.sync([...shipped, thresholds(1001)]),
        throwsFormatException,
      );
      expect(shipped.every((f) => f.version <= userVersionBase), isTrue);
    });
  });

  test('K-03 nothing is written before the farm row exists', () async {
    await expectLater(
      ParamStore(
        db,
        farmId: 'missing',
        blocklist: diskBlocklist(),
      ).sync(shipped),
      throwsA(predicate((e) => '$e'.contains('FOREIGN KEY constraint failed'))),
    );
    expect(await db.paramSetDao.all(), isEmpty);
  });
}
