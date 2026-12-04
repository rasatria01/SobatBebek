// M4 (T3-06): search terms, rank fusion on hand-computed lists, the relevance
// threshold and the safety scan of what is found.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/retrieval/params.dart';
import 'package:sobat_bebek/domain/retrieval/query.dart';
import 'package:sobat_bebek/domain/retrieval/ranking.dart';

import '../../support/record_app.dart';

Map<String, dynamic> _json() =>
    jsonDecode(File('assets/params/retrieval_v1.json').readAsStringSync())
        as Map<String, dynamic>;

RetrievalParams _params([Map<String, num> changed = const {}]) =>
    RetrievalParams.fromJson({
      ..._json(),
      for (final e in changed.entries) e.key: {'v': e.value},
    });

Passage _passage(
  String id, {
  KbStoreKind store = KbStoreKind.starter,
  String text = 'teks karangan',
  String? hash,
  String title = 'Judul',
}) => Passage(
  store: store,
  chunkId: id,
  sourceId: 's-$id',
  title: title,
  publisher: null,
  year: null,
  heading: '',
  text: text,
  hash: hash ?? '${store.name}-$id',
  kbVersion: null,
);

StoreHits _hits(
  List<Object> keyword, {
  List<(Object, double)> cosine = const [],
  KbStoreKind store = KbStoreKind.starter,
  int matched = 2,
}) {
  Passage of(Object p) =>
      p is Passage ? p : _passage(p as String, store: store);
  return (
    store: store,
    keyword: [for (final p in keyword) (passage: of(p), matchedTerms: matched)],
    cosine: [for (final (p, s) in cosine) (passage: of(p), similarity: s)],
  );
}

List<Found> _rank(
  List<StoreHits> stores, {
  int terms = 3,
  RetrievalParams? params,
}) => rankPassages(
  stores,
  terms: terms,
  params: params ?? _params(),
  blocklist: diskBlocklist(),
);

List<String> _ids(List<Found> found) => [
  for (final f in found) f.passage.chunkId,
];

Uint8List _float32(List<double> v) {
  final bytes = ByteData(v.length * 4);
  for (final (i, x) in v.indexed) {
    bytes.setFloat32(i * 4, x, Endian.little);
  }
  return bytes.buffer.asUint8List();
}

void main() {
  test('M4 rank fusion adds 1 / (60 + rank) from every list', () {
    final found = _rank([
      _hits(['a', 'b', 'c'], cosine: [('c', 0.9), ('a', 0.8), ('d', 0.7)]),
    ]);

    expect(_ids(found), ['a', 'c', 'b', 'd']);
    expect(
      [for (final f in found) f.score],
      [
        closeTo(1 / 61 + 1 / 62, 1e-12),
        closeTo(1 / 63 + 1 / 61, 1e-12),
        closeTo(1 / 62, 1e-12),
        closeTo(1 / 63, 1e-12),
      ],
    );
    expect((found[1].matchedTerms, found[1].similarity), (2, 0.9));
    expect((found[3].matchedTerms, found[3].similarity), (0, 0.7));
  });

  test('M4 the weight of a store scales its lists', () {
    final stores = [
      _hits(['a', 'b']),
      _hits(['u'], store: KbStoreKind.user),
    ];

    expect(_ids(_rank(stores)), ['a', 'u', 'b']);
    expect(_ids(_rank(stores, params: _params({'user_weight': 2}))), [
      'u',
      'a',
      'b',
    ]);
  });

  test('M4 only the top passages are kept, each text once', () {
    expect(
      _ids(
        _rank([
          _hits(['a', 'b', 'c', 'd', 'e', 'f', 'g']),
        ]),
      ),
      ['a', 'b', 'c', 'd', 'e'],
    );
    final twice = _rank([
      _hits([_passage('a', hash: 'sama')]),
      _hits([
        _passage('u', store: KbStoreKind.user, hash: 'sama'),
      ], store: KbStoreKind.user),
    ]);
    expect(_ids(twice), ['a']);
  });

  test('M4 a passage needs enough words of the question or a close vector', () {
    List<String> kept(int matched, int terms, [double? similarity]) => _ids(
      _rank([
        _hits(
          ['a'],
          matched: matched,
          cosine: [if (similarity != null) ('a', similarity)],
        ),
      ], terms: terms),
    );
    final close = _params().minCosine;

    expect(kept(1, 3), isEmpty);
    expect(kept(2, 3), ['a']);
    expect(kept(1, 1), ['a']);
    expect(kept(0, 0), isEmpty);
    expect(kept(1, 3, close), ['a']);
    expect(kept(1, 3, close - 0.001), isEmpty);
  });

  test(
    'M4 a passage the scan refuses is dropped and the next one moves up',
    () {
      final found = _rank([
        _hits([
          _passage('a', text: 'pakai ${blockedWord()} ini'),
          _passage('b', title: blockedWord()),
          'c',
        ]),
      ]);

      expect(_ids(found), ['c']);
    },
  );

  test('M4 vectors are ordered by cosine; unusable ones are left out', () {
    final found = nearest(
      [
        ('across', _float32([0, 1])),
        ('same', _float32([3, 0])),
        ('between', _float32([1, 1])),
        ('short', _float32([1])),
        ('zero', _float32([0, 0])),
        ('broken', _float32([double.nan, 1])),
      ],
      [1, 0],
      limit: 2,
    );

    expect([for (final (name, _) in found) name], ['same', 'between']);
    expect(found.last.$2, closeTo(0.70710678, 1e-6));
  });

  test('M4 a question becomes its telling words and their endings', () {
    final terms = queryTerms(
      'Kenapa telurnya bebek saya turun, TELUR kok sithik?',
      _params(),
    );

    expect(terms.map((t) => t.first), ['telurnya', 'turun']);
    expect(terms.first, containsAll(['telur', 'telurnya']));
    expect(terms.last, ['turun', 'turunnya']);
    // Javanese: pakan + e.
    expect(queryTerms('pakane', _params()).single, contains('pakan'));
    expect(queryTerms('apa itu bebeknya?', _params()), isEmpty);
    expect(queryTerms('?!... "" * ( ) -', _params()), isEmpty);
    expect(
      queryTerms(List.generate(100, (i) => 'kata${i}x').join(' '), _params()),
      hasLength(32),
    );
  });

  test('M4 nothing typed is read as an FTS5 operator', () {
    final terms = queryTerms('"a1" OR b2* NEAR(c3) text:d4 ^e5', _params());

    for (final term in terms) {
      for (final form in term) {
        expect(form, matches(RegExp(r'^[\p{L}\p{N}]+$', unicode: true)));
      }
    }
    expect(matchExpression(['x', 'y"z']), '"x" OR "y""z"');
  });

  test('M4 parameters out of range are refused', () {
    for (final (key, value) in [
      ('rrf_k', 0),
      ('top', 0),
      ('min_cosine', 1.5),
      ('user_weight', 0),
      ('min_matched_terms', 0),
    ]) {
      expect(() => _params({key: value}), throwsFormatException, reason: key);
    }
    final p = _params();
    expect((p.keywordLimit, p.cosineLimit, p.rrfK, p.top), (20, 20, 60, 5));
  });
}
