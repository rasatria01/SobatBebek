// P4 (T3-05): the starter build on invented sources, with and without a key
// (the network is faked), and the copy the phone keeps.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/kb/kb_file.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../tool/kb_builder.dart';
import '../../support/kb_fixture.dart';
import '../../support/llm_fake.dart';
import '../../support/record_app.dart';

const _key = 'TEST-ONLY-KB-KEY-67890';

/// Two documents: the first one chunk, the second two, of which the drug scan
/// hits the later; the third repeats the first.
Map<String, String> _sources() {
  final first = '## Kandang\nItik perlu alas kering. ${filler(220, 'alas')}';
  return {
    'a.md': sourceFile('kb-a', first),
    'b.md': sourceFile(
      'kb-b',
      '## Cahaya\n${filler(300, 'lampu')}\n'
          '## Lain\n${filler(300, 'rahasia')} ${blockedWord()}',
    ),
    'c.md': sourceFile('kb-c', first),
    'catatan.txt': 'bukan sumber',
  };
}

Reply _vectors(int count) {
  final vector = {'values': List.filled(768, 0.5)};
  return answer(
    200,
    jsonEncode(
      count == 1
          ? {'embedding': vector}
          : {'embeddings': List.filled(count, vector)},
    ),
  );
}

Directory _root([Map<String, String>? sources]) {
  final root = kbRoot(sources ?? _sources());
  addTearDown(() => root.deleteSync(recursive: true));
  return root;
}

T _query<T>(Directory root, T Function(Database db) read) {
  final db = sqlite3.open('${root.path}/$kbPath', mode: OpenMode.readOnly);
  try {
    return read(db);
  } finally {
    db.close();
  }
}

void main() {
  test('D-5 only sources with a confirmed licence are built in', () async {
    final root = _root({
      'a.md': sourceFile('kb-a', 'Sekam padi dijaga kering.'),
      'b.md': sourceFile('kb-b', 'Pakan dijaga kering.', cleared: false),
    });
    final report = await buildKb(root.path, keywordsOnly: true);
    expect(report.sources, 1);
    expect(report.skipped, ['kb-b']);
    expect(
      _query(root, (db) => db.select('SELECT id FROM kb_source').single['id']),
      'kb-a',
    );
  });

  test(
    'D-5 with no confirmed licence nothing is built and nothing replaced',
    () async {
      final root = _root({
        'a.md': sourceFile('kb-a', 'Sekam padi dijaga kering.', cleared: false),
      });
      await expectLater(
        buildKb(root.path, keywordsOnly: true),
        throwsA(isA<KbBuildException>()),
      );
      expect(File('${root.path}/$kbPath').existsSync(), isFalse);
      final local = await buildKb(
        root.path,
        keywordsOnly: true,
        includeUncleared: true,
      );
      expect(local.sources, 1);
      // A base of unconfirmed sources never lands where the app bundles it.
      expect(local.path, unclearedPath);
      expect(File('${root.path}/$unclearedPath').existsSync(), isTrue);
      expect(File('${root.path}/$kbPath').existsSync(), isFalse);
    },
  );

  test('P4 without a key the base is built for keyword search only', () async {
    final root = _root();
    final report = await buildKb(
      root.path,
      adapter: FakeAdapter([]),
      clock: const FixedClock(),
    );

    expect((report.sources, report.chunks, report.duplicates), (3, 3, 1));
    expect((report.embedded, report.calls, report.model), (0, 0, null));
    expect(report.excluded, [
      (source: 'kb-b', chunk: 'kb-b#2', heading: 'Lain'),
    ]);
    _query(root, (db) {
      final meta = db.select('SELECT * FROM kb_meta').single;
      expect(meta['kb_version'], report.version);
      expect(report.version, matches(r'^2026\.03\.10-[0-9a-f]{8}$'));
      expect(meta['built_at'], '2026-03-10T03:00:00.000Z');
      expect(meta['embedding_model'], isNull);
      expect(meta['dimensions'], isNull);
      expect(meta['params_version'], 1);
      expect(meta['blocklist_version'], 2);
      expect(meta['llm_version'], isNull);
      // The note of a source is not kept.
      expect(db.select('SELECT * FROM kb_source').columnNames, [
        'id',
        'title',
        'publisher',
        'year',
        'language',
        'url',
        'licence',
      ]);
      // Nothing of a refused chunk's text is shipped.
      final refused = db
          .select('SELECT * FROM kb_chunk WHERE excluded_from_answers = 1')
          .single;
      expect((refused['heading'], refused['text']), ('', ''));
      expect(refused['hash'], hasLength(64));
      expect(meta['source_count'], 3);
      expect(meta['chunk_count'], 3);
      expect(meta['excluded_count'], 1);
      expect(meta['embedded_count'], 0);
      expect(
        db
            .select('SELECT id FROM kb_chunk WHERE excluded_from_answers = 1')
            .single['id'],
        'kb-b#2',
      );
      List<Object?> found(String words) => [
        for (final row in db.select(
          'SELECT c.id FROM kb_fts JOIN kb_chunk c ON c.rid = kb_fts.rowid '
          'WHERE kb_fts MATCH ? ORDER BY c.id',
          [words],
        ))
          row['id'],
      ];
      // The source says "itik"; the synonym list lets "bebek" find it.
      expect(found('bebek'), ['kb-a#1']);
      expect(found('lampu'), ['kb-b#1']);
      expect(found('rahasia'), isEmpty);
      expect(found('title : panduan'), ['kb-a#1', 'kb-b#1']);
    });
  });

  test('P4 with a key every chunk but the excluded one is embedded', () async {
    final root = _root();
    final network = FakeAdapter([_vectors(1), _vectors(1)]);
    final report = await buildKb(
      root.path,
      key: _key,
      adapter: network,
      clock: const FixedClock(),
    );

    expect((report.embedded, report.calls), (2, 2));
    expect(report.model, 'gemini-embedding-2');
    for (final (i, request) in network.requests.indexed) {
      expect(request.headers['x-goog-api-key'], _key);
      expect(request.uri.toString(), isNot(contains(_key)));
      expect(network.bodies[i], isNot(contains(_key)));
      expect(network.bodies[i], isNot(contains('rahasia')));
      expect(network.bodies[i], contains('title: Panduan uji | text: '));
    }
    _query(root, (db) {
      final rows = db.select('SELECT id, embedding FROM kb_chunk ORDER BY id');
      expect(
        [for (final r in rows) (r['embedding'] as Uint8List?)?.length],
        [768 * 4, 768 * 4, null],
      );
      final bytes = rows.first['embedding'] as Uint8List;
      expect(ByteData.sublistView(bytes).getFloat32(0, Endian.little), 0.5);
      final meta = db.select('SELECT * FROM kb_meta').single;
      expect(meta['embedding_model'], 'gemini-embedding-2');
      expect(meta['dimensions'], 768);
      expect(meta['llm_version'], 2);
      expect(meta['embedded_count'], 2);
    });
    final file = File('${root.path}/$kbPath').readAsBytesSync();
    expect(latin1.decode(file), isNot(contains(_key)));
  });

  test('P4 a failed call leaves the earlier base as it was', () async {
    final root = _root();
    await buildKb(root.path);
    final before = File('${root.path}/$kbPath').readAsBytesSync();

    await expectLater(
      buildKb(
        root.path,
        key: _key,
        adapter: FakeAdapter([_vectors(1), answer(429, fixture('error_429'))]),
      ),
      throwsA(
        isA<KbBuildException>().having(
          (e) => e.message,
          'message',
          allOf(contains('quota'), isNot(contains(_key))),
        ),
      ),
    );
    expect(File('${root.path}/$kbPath').readAsBytesSync(), before);
  });

  test('P4 vectors are not dropped unless asked for', () async {
    final root = _root();
    await buildKb(
      root.path,
      key: _key,
      adapter: FakeAdapter([_vectors(1), _vectors(1)]),
    );
    final file = File('${root.path}/$kbPath');
    final before = file.readAsBytesSync();

    await expectLater(
      buildKb(root.path),
      throwsA(
        isA<KbBuildException>().having(
          (e) => e.message,
          'message',
          contains(keywordsOnlyFlag),
        ),
      ),
    );
    expect(file.readAsBytesSync(), before);
    // Asked for: no call is made, even with a key.
    final report = await buildKb(
      root.path,
      key: _key,
      keywordsOnly: true,
      adapter: FakeAdapter([]),
    );
    expect((report.embedded, report.calls), (0, 0));
  });

  test('P4 R4 a refused source field stops the build', () async {
    final word = blockedWord();
    for (final field in ['title', 'publisher', 'year', 'url', 'licence']) {
      final root = _root({
        'a.md': sourceFile('kb-a', 'isi').replaceFirst(
          RegExp('^$field: .*\$', multiLine: true),
          '$field: $word',
        ),
      });
      await expectLater(
        buildKb(root.path),
        throwsA(
          isA<KbBuildException>().having(
            (e) => e.message,
            'message',
            allOf(contains('$field of source kb-a'), isNot(contains(word))),
          ),
        ),
        reason: field,
      );
      expect(File('${root.path}/$kbPath').existsSync(), isFalse);
    }
  });

  test('P4 a build that fails while writing leaves no draft', () async {
    final root = _root();
    // A folder where the file belongs: the finished draft cannot take its place.
    Directory('${root.path}/$kbPath').createSync(recursive: true);
    await expectLater(buildKb(root.path), throwsA(isA<FileSystemException>()));
    expect(File('${root.path}/$kbPath.tmp').existsSync(), isFalse);
  });

  test('P4 calls are held back to stay under the minute limits', () async {
    final root = _root();
    final params = File('${root.path}/assets/params/kb_v1.json');
    params.writeAsStringSync(
      jsonEncode({
        ...kbJson(),
        'embed_texts_per_minute': {'v': 1},
      }),
    );
    final waits = <Duration>[];
    await buildKb(
      root.path,
      key: _key,
      adapter: FakeAdapter([_vectors(1), _vectors(1)]),
      wait: (d) async => waits.add(d),
    );
    expect(waits, [const Duration(seconds: 61)]);
  });

  test('P4 no sources, or one used twice, builds nothing', () async {
    for (final sources in [
      <String, String>{},
      {'a.md': sourceFile('x', 'isi'), 'b.md': sourceFile('x', 'lain')},
      {'a.md': 'tanpa kepala'},
    ]) {
      final root = _root(sources);
      await expectLater(buildKb(root.path), throwsA(isA<KbBuildException>()));
      expect(File('${root.path}/$kbPath').existsSync(), isFalse);
    }
  });

  test('P4 the phone keeps a copy of the shipped base', () async {
    final root = _root();
    final report = await buildKb(root.path);
    final asset = ByteData.sublistView(
      File('${root.path}/$kbPath').readAsBytesSync(),
    );
    final folder = Directory('${root.path}/phone');

    final copy = installKb(asset, folder)!;
    expect(readKbInfo(copy), (version: report.version, sources: 3));
    // A different file is replaced.
    copy.writeAsStringSync('lama');
    expect(() => readKbInfo(copy), throwsA(isA<SqliteException>()));
    expect(readKbInfo(installKb(asset, folder)!).version, report.version);
    // An app without a base leaves none behind.
    expect(installKb(null, folder), isNull);
    expect(copy.existsSync(), isFalse);
  });
}
