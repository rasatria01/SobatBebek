// M4 (T3-06): search over a starter base built from invented documents and over
// the farmer's store, offline and with the model faked. Excluded chunks are
// never given.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/kb/retriever.dart';
import 'package:sobat_bebek/domain/kb/chunker.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/retrieval/params.dart';
import 'package:sobat_bebek/domain/retrieval/ranking.dart';
import 'package:sobat_bebek/features/library/library_controller.dart';
import 'package:sobat_bebek/features/library/providers.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../../../tool/kb_builder.dart';
import '../../support/kb_fixture.dart';
import '../../support/llm_fake.dart';
import '../../support/record_app.dart';

const _key = 'TEST-ONLY-RETRIEVAL-KEY';

final _fixture = jsonDecode(
  File('test/fixtures/retrieval/queries_v1.json').readAsStringSync(),
) as Map<String, dynamic>;

final _params = RetrievalParams.fromJson(
  jsonDecode(File('assets/params/retrieval_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// A direction of [LlmParams.embeddingDimensions] numbers.
List<double> _axis(int at) => List.filled(768, 0.0)..[at] = 1;

Uint8List _float32(List<double> v) {
  final bytes = ByteData(v.length * 4);
  for (final (i, x) in v.indexed) {
    bytes.setFloat32(i * 4, x, Endian.little);
  }
  return bytes.buffer.asUint8List();
}

Reply _vectors(List<List<double>> vectors) => answer(
  200,
  jsonEncode(
    vectors.length == 1
        ? {
            'embedding': {'values': vectors.single},
          }
        : {
            'embeddings': [
              for (final v in vectors) {'values': v},
            ],
          },
  ),
);

/// A starter base of the fixture documents. With [embedded], document n points
/// along axis n.
Future<File> _base({bool embedded = false}) async {
  final documents = (_fixture['documents'] as List).cast<Map>();
  final root = kbRoot({
    for (final d in documents)
      '${d['id']}.md': sourceFile(
        d['id'] as String,
        d['body'] as String,
        title: d['title'] as String,
      ),
  });
  addTearDown(() => root.deleteSync(recursive: true));
  // The builder reads the sources in file name order, one call each.
  final names = [for (final d in documents) d['id'] as String]..sort();
  await buildKb(
    root.path,
    key: embedded ? _key : null,
    adapter: FakeAdapter([
      if (embedded)
        for (final name in names)
          _vectors([_axis(documents.indexWhere((d) => d['id'] == name))]),
    ]),
    clock: const FixedClock(),
    wait: (_) async {},
  );
  return File('${root.path}/$kbPath');
}

void _change(File base, String sql) => sqlite3.open(base.path)
  ..execute('PRAGMA ignore_check_constraints = ON')
  ..execute(sql)
  ..close();

void main() {
  late AppDatabase db;
  late String farm;
  late LlmParams llm;
  late List<String> logged;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    farm = (await newFarm(db, diskParams())).farmId;
    llm = shippedLlmParams();
    logged = [];
  });

  Retriever retriever(
    File? starter, {
    FakeAdapter? net,
    String? key = _key,
    bool exhausted = false,
    QuotaGuard? quota,
  }) {
    final guard =
        quota ??
        QuotaGuard(
          db,
          params: llm,
          paramVersion: 1,
          forcedExhausted: exhausted,
        );
    final log = Logger(sink: logged.add);
    return Retriever(
      db,
      farmId: farm,
      starter: starter,
      llm: GeminiClient(
        guard: guard,
        adapter: net ?? FakeAdapter([]),
        readKey: () async => key,
        logger: log,
      ),
      guard: guard,
      params: _params,
      blocklist: diskBlocklist(),
      log: log,
    );
  }

  /// A document of the farmer, one chunk for each of [chunks].
  Future<(String, List<String>)> document(
    List<({String text, bool excluded, List<double>? vector})> chunks, {
    String title = 'Catatan peternak',
    String? model,
  }) async {
    final source = await db.kbUserSourceDao.add(
      RawValuesInsertable({
        'farm_id': Variable(farm),
        'title': Variable(title),
        'year': const Variable('2025'),
        'origin': Variable(KbOrigin.text.code),
      }),
    );
    final ids = <String>[];
    for (final (i, c) in chunks.indexed) {
      ids.add(
        await db.kbUserChunkDao.add(
          KbUserChunksCompanion(
            farmId: Value(farm),
            sourceId: Value(source),
            ordinal: Value(i + 1),
            title: Value(title),
            heading: Value('Bagian ${i + 1}'),
            body: Value(c.text),
            topics: const Value(''),
            synonyms: Value(synonymsFor(c.text, kbParams())),
            hash: Value('$source-$i'),
            embedding: Value(c.vector == null ? null : _float32(c.vector!)),
            embedModel: Value(
              c.vector == null ? null : model ?? llm.embeddingModel,
            ),
            excludedFromAnswers: Value(c.excluded),
          ),
        ),
      );
    }
    return (source, ids);
  }

  List<String> ids(Retrieval r) => [
    for (final f in r.passages) f.passage.chunkId,
  ];

  test('M4 the query fixtures, offline and without a key', () async {
    final search = retriever(await _base(embedded: true), key: null);

    for (final query in (_fixture['queries'] as List).cast<Map>()) {
      final found = await search.search(query['q'] as String);
      expect(ids(found), query['expect'], reason: query['q'] as String);
      expect(found.semantic, isFalse);
    }
  });

  test('M4 a passage carries its source, version and hash', () async {
    final base = await _base();
    final found = (await retriever(base).search('sekam lantai')).passages;

    final p = found.single.passage;
    expect(
      (p.store, p.sourceId, p.title, p.publisher, p.year, p.heading),
      (
        KbStoreKind.starter,
        'fx-lantai',
        'Lantai',
        'Penerbit uji',
        '2020',
        'Alas kandang',
      ),
    );
    expect(p.text, contains('sekam'));
    expect(p.hash, matches(r'^[0-9a-f]{64}$'));
    expect(p.kbVersion, startsWith('2026.03.10-'));
  });

  test('M4 the vector finds what the words miss, in both stores', () async {
    final base = await _base(embedded: true);
    final (source, chunks) = await document([
      (text: 'catatan lain sekali', excluded: false, vector: _axis(2)),
    ]);
    final net = FakeAdapter([
      _vectors([_axis(2)]),
    ]);

    final found = await retriever(
      base,
      net: net,
    ).search('zzz qqq', refId: 'case-1');

    expect(found.semantic, isTrue);
    expect(ids(found), ['fx-air#1', chunks.single]);
    expect(found.passages.last.passage.sourceId, source);
    expect(found.passages.last.passage.year, '2025');
    expect(found.passages.last.passage.kbVersion, isNull);
    // The question goes to the embedding call, and into no log.
    expect(net.bodies.single, contains('zzz qqq'));
    expect(logged.join(), isNot(contains('zzz')));
    final audit = await db.select(db.auditEntries).get();
    expect(audit.where((a) => a.refId == 'case-1'), hasLength(2));
  });

  test('M4 keyword search remains when no vector can be had', () async {
    final base = await _base(embedded: true);
    const question = 'lantai becek';
    Future<void> byKeyword(Retriever search) async {
      final found = await search.search(question);
      expect(ids(found), ['fx-lantai#1']);
      expect(found.semantic, isFalse);
    }

    final offline = FakeAdapter([
      () async => throw const SocketException('Failed host lookup'),
    ]);
    await byKeyword(retriever(base, net: offline));
    expect(offline.requests, hasLength(1));
    await byKeyword(retriever(base, net: FakeAdapter([answer(500, '')])));
    await byKeyword(retriever(base, net: FakeAdapter([answer(200, '{}')])));
    expect(logged.join(), isNot(contains(question)));

    // Nothing is sent without a key, with no calls left or after a 429.
    final silent = FakeAdapter([]);
    await byKeyword(retriever(base, net: silent, key: null));
    await byKeyword(retriever(base, net: silent, exhausted: true));
    final quota = QuotaGuard(db, params: llm, paramVersion: 1);
    await quota.markExhausted(llm.embeddingModel);
    await byKeyword(retriever(base, net: silent, quota: quota));
    expect(silent.requests, isEmpty);
  });

  test('M4 nothing is sent that nothing could be compared with', () async {
    final net = FakeAdapter([]);
    final keywordOnly = await _base();
    await document([
      (text: 'lantai becek', excluded: false, vector: _axis(0)),
    ], model: 'model-lama');

    final found = await retriever(keywordOnly, net: net).search('lantai becek');

    expect(found.passages, hasLength(2));
    // A base of another model, or of other dimensions, is not compared either.
    for (final change in [
      "UPDATE kb_meta SET embedding_model = 'model-lama'",
      'UPDATE kb_meta SET dimensions = 256',
    ]) {
      final other = await _base(embedded: true);
      _change(other, change);
      expect(
        (await retriever(other, net: net).search('lantai becek')).semantic,
        isFalse,
      );
    }
    // Nor is a question with nothing to search for.
    await retriever(await _base(embedded: true), net: net).search('apa itu?');
    expect(net.requests, isEmpty);
  });

  test('M4 vectors of another model are not compared', () async {
    final base = await _base(embedded: true);
    final (_, old) = await document([
      (text: 'catatan lama', excluded: false, vector: _axis(1)),
    ], model: 'model-lama');

    final found = await retriever(
      base,
      net: FakeAdapter([
        _vectors([_axis(1)]),
      ]),
    ).search('zzz');

    expect(ids(found), ['fx-pakan#1']);
    expect(ids(found), isNot(contains(old.single)));
  });

  test('M4 an excluded chunk is never given, by either search', () async {
    final base = await _base(embedded: true);
    // As no builder would write it: excluded, yet indexed and with a vector.
    _change(
      base,
      "UPDATE kb_chunk SET excluded_from_answers = 1 WHERE id = 'fx-lantai#1'",
    );
    final (_, chunks) = await document([
      (text: 'lantai becek sekali', excluded: true, vector: null),
      (text: 'lantai becek di sudut', excluded: false, vector: _axis(0)),
    ]);
    // As the table refuses it: excluded, yet with a vector and in the index.
    await db.customStatement('PRAGMA ignore_check_constraints = ON');
    await db.kbUserChunkDao.edit(
      chunks.first,
      KbUserChunksCompanion(
        embedding: Value(_float32(_axis(0))),
        embedModel: Value(llm.embeddingModel),
      ),
    );
    await db.customStatement(
      'INSERT INTO kb_user_fts (rowid, title, heading, text, synonyms) '
      'SELECT rid, title, heading, text, synonyms FROM kb_user_chunk '
      'WHERE id = ?',
      [chunks.first],
    );

    for (final net in [
      FakeAdapter([
        _vectors([_axis(0)]),
      ]),
      FakeAdapter([answer(500, '')]),
    ]) {
      final found = await retriever(base, net: net).search('lantai becek');
      expect(ids(found), [chunks.last]);
    }
  });

  test('M4 a disabled, deleted or foreign document is not searched', () async {
    final (off, _) = await document([
      (text: 'lantai becek satu', excluded: false, vector: _axis(0)),
    ]);
    final (gone, _) = await document([
      (text: 'lantai becek dua', excluded: false, vector: _axis(0)),
    ]);
    final (_, removed) = await document([
      (text: 'lantai becek tiga', excluded: false, vector: _axis(0)),
    ]);
    final (_, kept) = await document([
      (text: 'lantai becek empat', excluded: false, vector: _axis(0)),
    ]);
    await db.kbUserSourceDao.edit(
      off,
      const KbUserSourcesCompanion(enabled: Value(false)),
    );
    await db.kbUserSourceDao.softDelete(gone);
    await db.kbUserChunkDao.softDelete(removed.single);
    final net = FakeAdapter([
      _vectors([_axis(0)]),
    ]);

    expect(ids(await retriever(null, net: net).search('lantai becek')), kept);
    farm = 'lain';
    expect(ids(await retriever(null, key: null).search('lantai')), isEmpty);
  });

  test('M4 text the current blocklist refuses is dropped', () async {
    final base = await _base();
    _change(
      base,
      "UPDATE kb_chunk SET text = text || ' ${blockedWord()}' "
      "WHERE id = 'fx-lantai#1'",
    );
    await document([
      (text: 'lantai becek ${blockedWord()}', excluded: false, vector: null),
    ]);

    // The chunk's own title, with the document's top heading, is not shown but
    // is scanned.
    final (_, titled) = await document([
      (text: 'lantai becek juga', excluded: false, vector: null),
    ]);
    await db.kbUserChunkDao.edit(
      titled.single,
      KbUserChunksCompanion(title: Value('Catatan\n${blockedWord()}')),
    );

    expect((await retriever(base).search('lantai becek')).passages, isEmpty);
  });

  test('M4 the app builds a search without a starter base or a key', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final folder = Directory.systemTemp.createTempSync('kb_app');
    addTearDown(() => folder.deleteSync(recursive: true));
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith(
          (ref) async => [
            ...diskParams(),
            (
              kind: ParamKind.llm,
              version: 2,
              text: File('assets/params/llm_v2.json').readAsStringSync(),
            ),
          ],
        ),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        kbAssetProvider.overrideWith((ref) async => null),
        kbFolderProvider.overrideWith((ref) async => folder),
      ],
    );
    addTearDown(container.dispose);
    final (_, chunks) = await document([
      (text: 'lantai becek', excluded: false, vector: null),
    ]);

    final search = await container.read(retrieverProvider.future);

    expect(search.starter, isNull);
    expect(ids(await search.search('lantai becek')), chunks);
  });

  test(
    'P-07 with the shipped guides switched off they are not searched',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final base = await _base();
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith(
            (ref) async => [
              ...diskParams(),
              (
                kind: ParamKind.llm,
                version: 2,
                text: File('assets/params/llm_v2.json').readAsStringSync(),
              ),
            ],
          ),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          kbFileProvider.overrideWith((ref) async => base),
        ],
      );
      addTearDown(container.dispose);
      expect((await container.read(retrieverProvider.future)).starter, base);

      await container.read(libraryControllerProvider).setBuiltin(false);

      expect((await container.read(retrieverProvider.future)).starter, isNull);
      await container.read(libraryControllerProvider).setBuiltin(true);
      expect((await container.read(retrieverProvider.future)).starter, base);
    },
  );

  test('M4 an unreadable starter base leaves the own documents', () async {
    final broken = File(
      '${Directory.systemTemp.createTempSync('kb_broken').path}/kb.sqlite',
    )..writeAsStringSync('bukan basis data');
    addTearDown(() => broken.parent.deleteSync(recursive: true));
    final (_, chunks) = await document([
      (text: 'lantai becek', excluded: false, vector: null),
    ]);

    expect(ids(await retriever(broken).search('lantai becek')), chunks);
    expect(logged.join(), isNot(contains('becek')));
  });
}
