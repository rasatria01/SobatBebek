// P-07 (T3-07, D-5) adding documents on the phone: the import fixtures (pasted
// text, .txt, .docx, a text PDF, a scanned PDF, a file over 20 MB and a leaflet
// with doses), the embedding queue and Pustaka. Every
// document is invented; the refused words are read from the shipped blocklist.
// PDFs are made with the pdf package and read with pdfium. No network: the
// transcription is the recorded one (spike/gemini/record_ocr_test.dart).

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show Pdfrx;
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/kb/library_store.dart';
import 'package:sobat_bebek/data/kb/retriever.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/domain/kb/library.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/retrieval/params.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';
import 'package:sobat_bebek/domain/retrieval/ranking.dart';
import 'package:sobat_bebek/features/chat/sources.dart';
import 'package:sobat_bebek/features/library/library_controller.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';
import 'package:sobat_bebek/data/kb/kb_file.dart';
import 'package:sobat_bebek/features/library/providers.dart';
import 'package:sobat_bebek/features/library/read_file.dart';
import 'package:sobat_bebek/features/library/sources.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/settings/ai/providers.dart';
import 'package:sobat_bebek/llm/app_llm.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../support/docx.dart';
import '../support/kb_fixture.dart';
import '../support/llm_fake.dart';
import '../support/record_app.dart';

final llm = shippedLlmParams();

LibraryParams libraryParams() => LibraryParams.fromJson(
  jsonDecode(File(libraryAsset).readAsStringSync()) as Map<String, dynamic>,
);

List<ParamFile> params() => [
  ...caseParams(),
  (
    kind: ParamKind.llm,
    version: 1,
    text: File('assets/params/llm_v1.json').readAsStringSync(),
  ),
];

/// A refused amount, put together from the shipped list.
String blockedAmount() => '5 ${unitOnlyAfterNumber(diskBlocklist())}';

/// A PDF with one page for each of [pages]; an empty one holds only a drawing.
Future<Uint8List> pdfOf(List<String> pages) {
  final document = pw.Document();
  for (final text in pages) {
    document.addPage(
      pw.Page(
        build: (_) => text.isEmpty
            ? pw.Container(width: 200, height: 200, decoration: _grey)
            : pw.Paragraph(text: text),
      ),
    );
  }
  return document.save();
}

const _grey = pw.BoxDecoration(border: pw.Border());

/// The vectors of an answer to an embedding request for [count] texts.
Reply vectors(int count) {
  final one = {'values': List.filled(llm.embeddingDimensions, 0.5)};
  return answer(
    200,
    jsonEncode(
      count == 1 ? {'embedding': one} : {'embeddings': List.filled(count, one)},
    ),
  );
}

/// The recorded transcription of an invented page.
Reply transcription() => answer(
  200,
  jsonEncode((jsonDecode(fixture('ocr_v1_page')) as Map)['response']),
);

Reply offline() =>
    () async => throw const SocketException('no network');

final photo = (
  bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1]),
  mimeType: 'image/png',
);

/// A store whose saving waits for [held].
class _SlowStore extends LibraryStore {
  _SlowStore(super.db, String farmId, this.held) : super(farmId: farmId);

  final Completer<void> held;

  @override
  Future<String> add(
    SourceFields fields,
    KbOrigin origin,
    List<PlannedChunk> chunks,
  ) async {
    await held.future;
    return super.add(fields, origin, chunks);
  }
}

// A widget test cannot wait for another isolate: the work runs in place.
Future<R> inPlace<R>(R Function() work) async => work();

void main() {
  late AppDatabase db;
  late LibraryStore store;
  late String farmId;

  setUpAll(() {
    Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;
  });
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    farmId = (await newFarm(db, params())).farmId;
    store = LibraryStore(db, farmId: farmId);
  });
  tearDown(() => db.close());

  QuotaGuard guard() => QuotaGuard(db, params: llm, paramVersion: 1);

  LlmProvider client(FakeAdapter net, {String? key = 'TEST-ONLY-KEY'}) =>
      GeminiClient(guard: guard(), readKey: () async => key, adapter: net);

  /// A search with no key and no network.
  Future<List<String>> found(String question) async {
    final retriever = Retriever(
      db,
      farmId: farmId,
      starter: null,
      llm: client(FakeAdapter([]), key: null),
      guard: guard(),
      params: RetrievalParams.fromJson(
        jsonDecode(File('assets/params/retrieval_v1.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
      blocklist: diskBlocklist(),
    );
    final result = await retriever.search(question);
    return [for (final f in result.passages) f.passage.text];
  }

  Future<String> save(
    String text, {
    String title = 'Catatan karangan',
    KbOrigin origin = KbOrigin.text,
  }) => store.add(
    (title: title, publisher: null, year: null),
    origin,
    planDocument(
      text,
      title: title,
      kb: kbParams(),
      blocklist: diskBlocklist(),
    ),
  );

  /// Whether [word] is still anywhere in the pages of the search index.
  Future<bool> inIndex(String word) async {
    final rows = await db
        .customSelect('SELECT block FROM kb_user_fts_data')
        .get();
    return rows.any(
      (r) => String.fromCharCodes(r.read<Uint8List>('block')).contains(word),
    );
  }

  test(
    'P-07 D-5 the privacy texts name the title and promise no single send',
    () {
      final l10n = lookupAppLocalizations(const Locale('id'));
      for (final text in [
        l10n.libraryHowBody,
        l10n.libraryEmptyBody,
        l10n.libraryImportHow,
        l10n.aiPrivacyBody,
        l10n.libraryQuoteSent,
      ]) {
        expect(text, contains('nama'));
        expect(text, isNot(contains('sekali')));
      }
    },
  );

  test(
    'P-07 D-5 a deleted or renamed document leaves no word in the index',
    () async {
      final id = await save(
        'Catatan: qvbody ada di lantai kandang itik petelur, dan lantai '
        'dijaga kering setiap hari memakai sekam padi yang bersih.',
        title: 'Xkztitle',
      );
      expect(await inIndex('qvbody'), isTrue);
      expect(await store.rename(id, 'Nama baru'), isTrue);
      expect(await inIndex('xkztitle'), isFalse);
      expect(await inIndex('qvbody'), isTrue);
      await store.delete(id);
      expect(await inIndex('qvbody'), isFalse);
    },
  );

  test(
    'P-07 D-5 renaming a deleted document says so and writes nothing',
    () async {
      final id = await save('lantai kandang');
      await store.delete(id);
      expect(await store.rename(id, 'Hidup lagi'), isFalse);
      expect((await store.documents()).map((d) => d.source.title), isEmpty);
    },
  );

  Future<LlmFailure?> embed(
    FakeAdapter net, {
    String? key = 'TEST-ONLY-KEY',
    List<Duration>? waits,
    int maxRequests = 8,
  }) => store.embedPending(
    llm: client(net, key: key),
    model: llm.embeddingModel,
    kb: kbParams(),
    blocklist: diskBlocklist(),
    maxRequests: maxRequests,
    wait: (d) async => waits?.add(d),
  );

  test('P-07 a text PDF is read and searchable without a key', () async {
    final pages = await readPdfText(
      await pdfOf(['Alas kandang karangan dijaga kering memakai sekam padi.']),
      libraryParams(),
    );
    expect(textlessPages(pages, libraryParams()), isEmpty);
    await save(pages.join('\n\n'), origin: KbOrigin.pdf);

    final source = (await db.kbUserSourceDao.all()).single;
    expect((source.origin, source.farmId), (KbOrigin.pdf, farmId));
    expect(await found('sekam kandang'), [contains('dijaga kering')]);
  });

  test('P-07 a scanned PDF is told apart: no page has a text layer', () async {
    final pages = await readPdfText(await pdfOf(['', '']), libraryParams());
    expect(textlessPages(pages, libraryParams()), [1, 2]);
  });

  test('P-07 a PDF that is not one, or too long, is refused', () async {
    Future<PdfProblem> problem(Uint8List bytes, LibraryParams p) async {
      try {
        await readPdfText(bytes, p);
      } on PdfReadException catch (error) {
        return error.problem;
      }
      fail('read');
    }

    final short = LibraryParams.fromJson({
      ...jsonDecode(File(libraryAsset).readAsStringSync())
          as Map<String, dynamic>,
      'max_pages': {'v': 1},
    });
    expect(
      await problem(Uint8List.fromList([1, 2, 3]), libraryParams()),
      PdfProblem.unreadable,
    );
    expect(
      await problem(await pdfOf(['satu', 'dua']), short),
      PdfProblem.tooManyPages,
    );
  });

  test('P-07 a leaflet with doses: those parts are kept, never searched or '
      'sent', () async {
    final pages = await readPdfText(
      await pdfOf([
        filler(300, 'lantai'),
        '${filler(300, 'sekam')}\n${blockedWord()} ${blockedAmount()}',
      ]),
      libraryParams(),
    );
    await save(pages.join('\n\n'), origin: KbOrigin.pdf);

    final chunks = await db.kbUserChunkDao.all();
    expect([for (final c in chunks) c.excludedFromAnswers], [false, true]);
    expect(diskBlocklist().isBlocked(chunks.last.body), isTrue);
    final document = (await store.documents()).single;
    expect((document.ready, document.excluded), (1, 1));
    expect(await found('sekam kata1'), everyElement(startsWith('lantai')));

    final net = FakeAdapter([vectors(1)]);
    expect(await embed(net), isNull);
    expect(net.requests, hasLength(1));
    expect(diskBlocklist().isBlocked(net.bodies.single), isFalse);
    final embedded = await db.kbUserChunkDao.all();
    expect(embedded.first.embedding, hasLength(llm.embeddingDimensions * 4));
    expect(embedded.last.embedding, isNull);
  });

  test('P-07 an amount cut apart by a heading excludes both parts', () {
    final unit = unitOnlyAfterNumber(diskBlocklist());
    final plan = planDocument(
      '## Satu\n${filler(250)} 5\n## Dua\n$unit ${filler(250, 'lain')}',
      title: 'Catatan karangan',
      kb: kbParams(),
      blocklist: diskBlocklist(),
    );
    expect(plan, hasLength(2));
  });

  test('P-07 control characters cannot split a refused word', () {
    final word = blockedWord();
    final split = '${word.substring(0, 2)}\u0003${word.substring(2)}';
    expect(diskBlocklist().isBlocked(cleanText(split)), isTrue);
    expect(cleanText('satu\r\ndua\u0000 '), 'satu\ndua');
  });

  test('P-07 the title and the other fields are scanned and bounded', () {
    bool fits(String title, [String? publisher]) => fieldsFit(
      (title: title, publisher: publisher, year: null),
      libraryParams(),
      diskBlocklist(),
    );
    expect(fits('Panduan karangan'), isTrue);
    expect(fits(' '), isFalse);
    expect(fits('a' * 121), isFalse);
    expect(fits('Panduan', blockedWord()), isFalse);
  });

  test('P-07 only JPEG, PNG and WebP pictures are taken', () {
    expect(imageType(photo.bytes), 'image/png');
    expect(imageType(Uint8List.fromList([0xFF, 0xD8, 0xFF])), 'image/jpeg');
    expect(imageType(Uint8List.fromList('GIF89a'.codeUnits)), isNull);
  });

  test('P-07 a 429 stops the queue: nothing is tried again', () async {
    await save('lantai satu', title: 'Satu');
    await save('lantai dua', title: 'Dua');
    final net = FakeAdapter([answer(429, fixture('error_429'))]);
    expect(await embed(net), LlmFailure.quota);
    // The model is closed for the day, so a second run sends nothing.
    expect(await embed(net), LlmFailure.quota);
    expect(net.requests, hasLength(1));
    expect(
      (await db.kbUserChunkDao.all()).map((c) => c.embedding),
      everyElement(isNull),
    );
  });

  test('P-07 without a key nothing is sent or counted', () async {
    await save('lantai kandang');
    final net = FakeAdapter([]);
    expect(await embed(net, key: null), LlmFailure.noKey);
    expect(net.requests, isEmpty);
    expect(await guard().today(), isEmpty);
    expect(await found('lantai'), hasLength(1));
  });

  test('P-07 the queue skips what is switched off or deleted, and a deleted '
      'document stays as soft-deleted rows', () async {
    final off = await save('lantai satu', title: 'Satu');
    final gone = await save('lantai dua', title: 'Dua');
    await save('lantai tiga', title: 'Tiga');
    await store.setEnabled(off, false);
    await store.delete(gone);

    expect(await found('lantai'), [contains('tiga')]);
    final net = FakeAdapter([vectors(1)]);
    expect(await embed(net), isNull);
    expect(net.requests, hasLength(1));
    expect(net.bodies.single, contains('lantai tiga'));
    expect((await store.documents()).map((d) => d.source.title), [
      'Tiga',
      'Satu',
    ]);
    final rows = await db.select(db.kbUserChunks).get();
    expect(rows, hasLength(3));
    final blank = rows.singleWhere((c) => c.deletedAt != null);
    expect([
      blank.title,
      blank.heading,
      blank.body,
      blank.topics,
      blank.synonyms,
      blank.hash,
    ], everyElement(isEmpty));
    expect((blank.embedding, blank.embedModel), (null, null));
    final source = (await db.select(db.kbUserSources).get()).singleWhere(
      (s) => s.deletedAt != null,
    );
    expect((source.title, source.publisher, source.year), ('', null, null));
  });

  test('P-07 invisible characters are removed and lookalike letters exclude a '
      'part', () {
    final list = diskBlocklist();
    final word = blockedWord();
    for (final hidden in [
      0x2061,
      0x2063,
      0x180E,
      0xFE0F,
      0xE0020,
      0x2066,
      0x200B,
    ]) {
      final split = word.replaceRange(2, 2, String.fromCharCode(hidden));
      expect(list.isBlocked(cleanText(split)), isTrue, reason: '$hidden');
      expect(list.refusesImported(split), isTrue, reason: '$hidden');
    }
    // Cyrillic a, math bold a, Greek omicron inside a word, a lone Cyrillic o.
    for (final text in ['k\u0430ta', 'k\u{1D41A}ta', 'k\u03BFta', '\u043E']) {
      expect(Blocklist.hasLookalike(text), isTrue, reason: text);
      final plan = planDocument(
        'Lantai $text kandang.',
        title: 'Catatan karangan',
        kb: kbParams(),
        blocklist: list,
      );
      expect(plan.single.excluded, isTrue);
    }
    expect(
      fieldsFit(
        (title: 'k\u0430ta', publisher: null, year: null),
        libraryParams(),
        list,
      ),
      isFalse,
    );
  });

  test(
    'P-07 a stored part with a lookalike letter is not found or sent',
    () async {
      // As a restored or older row could be: stored as if it may be answered from.
      final plan = planDocument(
        'lantai kаta',
        title: 'Catatan karangan',
        kb: kbParams(),
        blocklist: diskBlocklist(),
      );
      await store.add(
        (title: 'Catatan karangan', publisher: null, year: null),
        KbOrigin.text,
        [(chunk: plan.single.chunk, excluded: false)],
      );
      expect(await found('lantai'), isEmpty);
      final net = FakeAdapter([]);
      expect(await embed(net), isNull);
      expect(net.requests, isEmpty);
    },
  );

  test('P-07 the ordinary typography of a guide is kept', () {
    const text =
        'Suhu 25\u00B0C atau 25\u00BAC \u2013 \u201Ckering\u201D \u2014 \u2018baik\u2019\u2026\n'
        '\u2022 Luas 2 \u00D7 3 m\u00B2, \u00BD bagian \u2192 \u00B15%, \u2265 4 \u2264 6.\n'
        '\u00B5m, \u03B2-karoten, \u03B1 dan \u0394, bab \u2161, \u2460, e\uFB03sien, caf\u00E9, Ma\u2019ruf.';
    expect(Blocklist.hasLookalike(cleanText(text)), isFalse);
    final plan = planDocument(
      '\uF0B7 $text',
      title: 'Catatan karangan',
      kb: kbParams(),
      blocklist: diskBlocklist(),
    );
    expect(plan.single.excluded, isFalse);
    expect(cleanText('cafe\u0301 ka\u00AD\nta'), 'cafe ka-\nta');
  });

  test(
    'P-07 a photo is written anew: upright, smaller and without metadata',
    () {
      final picture = img.Image(width: 3000, height: 1000)
        ..exif.imageIfd.orientation = 6
        ..exif.imageIfd['ImageDescription'] = img.IfdValueAscii('RAHASIA');
      final raw = img.encodeJpg(picture);
      expect(latin1.decode(raw), contains('RAHASIA'));
      final clean = preparePhoto(raw, libraryParams())!;
      expect(latin1.decode(clean.bytes), isNot(contains('RAHASIA')));
      expect(latin1.decode(clean.bytes), isNot(contains('Exif')));
      final read = img.decodeJpg(clean.bytes)!;
      expect((read.width, read.height), (683, 2048));

      final png = img.encodePng(
        img.Image(width: 4, height: 4)..textData = {'Comment': 'RAHASIA'},
      );
      expect(latin1.decode(png), contains('RAHASIA'));
      final other = preparePhoto(png, libraryParams())!;
      expect(other.mimeType, 'image/jpeg');
      expect(latin1.decode(other.bytes), isNot(contains('RAHASIA')));
      expect(preparePhoto(photo.bytes, libraryParams()), isNull);
    },
  );

  test('P-07 a PDF with too much text is refused', () async {
    final short = LibraryParams.fromJson({
      ...jsonDecode(File(libraryAsset).readAsStringSync())
          as Map<String, dynamic>,
      'max_text_runes': {'v': 5},
    });
    await expectLater(
      readPdfText(await pdfOf(['lantai kandang']), short),
      throwsA(
        isA<PdfReadException>().having(
          (e) => e.problem,
          'problem',
          PdfProblem.tooMuchText,
        ),
      ),
    );
  });

  test('P-07 a refused request leaves its document and goes on', () async {
    await save('lantai satu', title: 'Satu');
    await save('lantai dua', title: 'Dua');
    final net = FakeAdapter([answer(400, '{}'), vectors(1)]);
    expect(await embed(net), isNull);
    expect(net.requests, hasLength(2));
    expect(await store.pending(llm.embeddingModel), hasLength(1));
    // An answer that cannot be used does the same.
    final bad = FakeAdapter([answer(200, '{}')]);
    expect(await embed(bad), isNull);
    expect(bad.requests, hasLength(1));
  });

  test('P-07 the limit of a minute holds across runs and isolates', () async {
    final pace = EmbedPace();
    final waits = <Duration>[];
    Future<void> run() => store.embedPending(
      llm: client(FakeAdapter([vectors(1)])),
      model: llm.embeddingModel,
      kb: kbParams(),
      blocklist: diskBlocklist(),
      maxRequests: 8,
      pace: pace,
      wait: (d) async => waits.add(d),
    );
    await save('lantai satu', title: 'Satu');
    await run();
    pace.texts = kbParams().embedTextsPerMinute;
    await save('lantai dua', title: 'Dua');
    await run();
    expect(waits, [const Duration(seconds: 61)]);
    // A run that did not make the last request waits it out.
    waits.clear();
    await save('lantai tiga', title: 'Tiga');
    expect(await embed(FakeAdapter([vectors(1)]), waits: waits), isNull);
    expect(waits, [const Duration(seconds: 61)]);
  });

  test('P-07 a run is bounded and keeps under the limit of a minute', () async {
    for (var i = 0; i < 3; i++) {
      await save(
        [for (var j = 0; j < 10; j++) filler(500, 'bab$i$j')].join('\n\n'),
        title: 'Buku $i',
      );
    }
    final waits = <Duration>[];
    final waiting = await store.pending(llm.embeddingModel);
    final first = waiting.where((r) => r.title == 'Buku 0').length;
    final net = FakeAdapter([vectors(first), vectors(first)]);
    expect(await embed(net, waits: waits, maxRequests: 2), isNull);
    expect(net.requests, hasLength(2));
    expect(waits, [const Duration(seconds: 61)]);
    expect(await store.pending(llm.embeddingModel), hasLength(first));
  });

  test('P-07 the queue runs from the controller the daily job uses', () async {
    FlutterSecureStorage.setMockInitialValues({apiKeyName: 'TEST-ONLY-KEY'});
    await save('lantai kandang');
    final net = FakeAdapter([vectors(1)]);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => params()),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        kbParamsProvider.overrideWith((ref) async => kbParams()),
        libraryParamsProvider.overrideWith((ref) async => libraryParams()),
        llmAdapterProvider.overrideWithValue(net),
      ],
    );
    addTearDown(container.dispose);
    await container.read(libraryControllerProvider).embed();
    expect((await db.kbUserChunkDao.all()).single.embedding, isNotNull);
  });

  test('P-07 with the quota used up nothing is sent, and the document is still '
      'found', () async {
    FlutterSecureStorage.setMockInitialValues({apiKeyName: 'TEST-ONLY-KEY'});
    await save('lantai kandang');
    final net = FakeAdapter([]);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => params()),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        kbParamsProvider.overrideWith((ref) async => kbParams()),
        libraryParamsProvider.overrideWith((ref) async => libraryParams()),
        llmAdapterProvider.overrideWithValue(net),
        forceExhaustedProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(libraryControllerProvider);
    expect(await controller.cannotRead(), LlmFailure.quota);
    await controller.embed();
    expect(net.requests, isEmpty);
    expect(await found('lantai'), hasLength(1));
  });

  /// The library, opened from Settings; [picked] is what the file picker gives.
  Future<void> openLibrary(
    WidgetTester tester, {
    FakeAdapter? net,
    PickedFile? picked,
    List<String>? pages,
    LibraryStore? slow,
    List<KbListing> builtin = const [],
  }) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => params()),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          kbParamsProvider.overrideWith((ref) async => kbParams()),
          libraryParamsProvider.overrideWith((ref) async => libraryParams()),
          llmAdapterProvider.overrideWithValue(net ?? FakeAdapter([])),
          builtinListingProvider.overrideWith((ref) async => builtin),
          if (slow != null) libraryStoreProvider.overrideWith((ref) => slow),
          filePickerProvider.overrideWithValue((_) async => picked),
          offloadProvider.overrideWithValue(inPlace),
          pdfTextProvider.overrideWithValue((_, _) async => pages ?? []),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(l10n.libraryTitle),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, l10n.libraryTitle);
  }

  testWidgets(
    'P-07 an empty library says where documents go and what is sent',
    (tester) async {
      await openLibrary(tester);
      expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
      expect(find.text(l10n.libraryEmptyBody), findsOneWidget);
      expect(find.text(l10n.libraryBuiltinNone), findsOneWidget);
      expect(find.text(l10n.libraryEmptyAdd), findsOneWidget);
    },
  );

  testWidgets('P-07 pasted text is saved and its page opens', (tester) async {
    await openLibrary(tester);
    await tapText(tester, l10n.libraryEmptyAdd);
    expect(find.text(l10n.libraryPhotoLater), findsOneWidget);
    await tapText(tester, l10n.libraryPaste);
    await type(tester, l10n.libraryFieldText, 'Alas kandang dijaga kering.');
    await type(tester, l10n.libraryFieldName, 'Catatan musim hujan');
    expect(find.text(l10n.libraryImportHow), findsOneWidget);
    await tapText(tester, l10n.libraryImportSave);

    final source = (await db.kbUserSourceDao.all()).single;
    expect(
      (source.origin, source.title),
      (KbOrigin.text, 'Catatan musim hujan'),
    );
    expect(find.text(l10n.libraryEnabled), findsOneWidget);
    expect(await found('alas kandang'), [contains('dijaga kering')]);
  });

  testWidgets('P-07 a name is needed before a document is saved', (
    tester,
  ) async {
    await openLibrary(tester);
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPaste);
    await type(tester, l10n.libraryFieldText, 'lantai kering');
    await tapText(tester, l10n.libraryImportSave);
    expect(find.text(l10n.libraryNeedName), findsOneWidget);
    expect(await db.kbUserSourceDao.all(), isEmpty);
  });

  testWidgets('P-07 a .txt file is read, named after the file and saved', (
    tester,
  ) async {
    await openLibrary(
      tester,
      picked: (
        name: 'catatan hujan.txt',
        bytes: Uint8List.fromList(utf8.encode('Atap bocor, lantai becek.')),
      ),
    );
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    expect(textOf(tester, l10n.libraryFieldName), 'catatan hujan');
    await tapText(tester, l10n.libraryImportSave);
    final source = (await db.kbUserSourceDao.all()).single;
    expect((source.origin, source.title), (KbOrigin.txt, 'catatan hujan'));
    expect(await found('lantai becek'), [contains('lantai becek')]);
  });

  testWidgets('P-07 a .docx file is read and saved', (tester) async {
    await openLibrary(
      tester,
      picked: (
        name: 'modul pakan.docx',
        bytes: docxOf(['Pakan jangan basah.', 'Simpan di tempat kering.']),
      ),
    );
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    await tapText(tester, l10n.libraryImportSave);
    final source = (await db.kbUserSourceDao.all()).single;
    expect((source.origin, source.title), (KbOrigin.docx, 'modul pakan'));
    expect(await found('pakan basah'), [contains('Pakan jangan basah')]);
  });

  testWidgets('P-07 a text PDF is read and saved', (tester) async {
    await openLibrary(
      tester,
      picked: (name: 'selebaran.pdf', bytes: Uint8List(4)),
      pages: [filler(300, 'lantai')],
    );
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    await tapText(tester, l10n.libraryImportSave);
    expect((await db.kbUserSourceDao.all()).single.origin, KbOrigin.pdf);
  });

  testWidgets('P-07 a file over 20 MB is refused and nothing is saved', (
    tester,
  ) async {
    await openLibrary(tester, picked: (name: 'besar.pdf', bytes: null));
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    expect(find.text(l10n.libraryFileTooBig(20)), findsOneWidget);
    expect(find.text(l10n.libraryImportTitle), findsNothing);
    expect(await db.kbUserSourceDao.all(), isEmpty);
  });

  testWidgets('P-07 a scanned PDF or a file of another kind is refused', (
    tester,
  ) async {
    await openLibrary(
      tester,
      picked: (name: 'scan.pdf', bytes: Uint8List(4)),
      pages: ['', ''],
    );
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    expect(find.text(l10n.libraryFileNoText), findsOneWidget);
    expect(await db.kbUserSourceDao.all(), isEmpty);
  });

  test('P-07 a file of another kind, or not UTF-8, is refused', () async {
    Future<FileProblem> problem(String name, List<int> bytes) async {
      try {
        await readPicked(
          (name: name, bytes: Uint8List.fromList(bytes)),
          libraryParams(),
          (_, _) async => [],
          inPlace,
        );
      } on FileReadException catch (error) {
        return error.problem;
      }
      fail('read');
    }

    expect(await problem('a.exe', [1, 2]), FileProblem.unsupported);
    expect(await problem('a.txt', [0xFF, 0xFE, 0x00]), FileProblem.unreadable);
    expect(await problem('a.docx', [1, 2, 3]), FileProblem.unreadable);
    expect(await problem('a.txt', const []), FileProblem.noText);
  });

  test('P-07 a 20 MB limit holds, and a 1 MB text file is not refused', () {
    expect(libraryParams().maxFileBytes, 20 << 20);
    final text = List.filled(1 << 20, 'a').join();
    expect(text.runes.length <= libraryParams().maxTextRunes, isTrue);
  });

  testWidgets('P-07 a leaflet with doses: held, named, never on the screen', (
    tester,
  ) async {
    final refused = '${blockedWord()} ${blockedAmount()}';
    await openLibrary(
      tester,
      picked: (name: 'selebaran.pdf', bytes: Uint8List(4)),
      pages: [filler(300, 'lantai'), '${filler(300, 'sekam')}\n$refused'],
    );
    bool onScreen() => tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .any((t) => diskBlocklist().isBlocked(t.data ?? ''));

    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPickFile);
    await tapText(tester, l10n.libraryImportSave);
    final chunks = await db.kbUserChunkDao.all();
    expect(chunks.where((c) => c.excludedFromAnswers), hasLength(1));
    expect(chunks.where((c) => !c.excludedFromAnswers), hasLength(1));
    expect(find.text(l10n.libraryHeldTitle), findsOneWidget);
    expect(find.text(l10n.libraryHeldPart), findsOneWidget);
    expect(onScreen(), isFalse);
    // The held part is never found, nor embedded.
    expect(await found(blockedWord()), isEmpty);

    // Renamed, switched off, then deleted.
    Future<void> reveal(String text) => tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      field(l10n.libraryFieldName),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await type(tester, l10n.libraryFieldName, 'Selebaran baru');
    await reveal(l10n.libraryRename);
    await tapText(tester, l10n.libraryRename);
    expect((await db.kbUserSourceDao.all()).single.title, 'Selebaran baru');
    expect((await db.kbUserChunkDao.all()).map((c) => c.title).toSet(), {
      'Selebaran baru',
    });
    await reveal(l10n.libraryEnabled);
    await tapText(tester, l10n.libraryEnabled);
    expect((await db.kbUserSourceDao.all()).single.enabled, isFalse);
    await reveal(l10n.libraryDelete);
    await tapText(tester, l10n.libraryDelete);
    expect(find.text(l10n.libraryDeleteBody('Selebaran baru')), findsOneWidget);
    await tapText(tester, l10n.libraryDeleteConfirm);
    expect(await db.kbUserSourceDao.all(), isEmpty);
    expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
  });

  testWidgets('P-07 a document switched off is listed and never retrieved', (
    tester,
  ) async {
    await save('Alas kandang dijaga kering memakai sekam.');
    expect(await found('sekam kandang'), hasLength(1));
    await openLibrary(tester);
    await tapText(tester, 'Catatan karangan');
    await tapText(tester, l10n.libraryEnabled);
    expect((await db.kbUserSourceDao.all()).single.enabled, isFalse);
    expect(await found('sekam kandang'), isEmpty);
  });

  testWidgets('P-07 the guides shipped with the app can be switched off', (
    tester,
  ) async {
    await save('Alas kandang dijaga kering memakai sekam.');
    await openLibrary(
      tester,
      builtin: const [
        (
          title: 'Panduan uji',
          publisher: 'Penerbit uji',
          year: '2020',
          licence: 'uji',
        ),
      ],
    );
    expect((await db.farmDao.current())!.useBuiltinKb, isTrue);
    await tester.scrollUntilVisible(
      find.text(l10n.libraryBuiltinSwitch),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, l10n.libraryBuiltinList);
    expect(find.text('Panduan uji · 2020'), findsOneWidget);
    expect(
      find.text(l10n.libraryBuiltinLine('Penerbit uji', 'uji')),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapText(tester, l10n.libraryBuiltinSwitch);
    expect((await db.farmDao.current())!.useBuiltinKb, isFalse);
    expect(find.text(l10n.libraryBuiltinList), findsNothing);
    // The farmer's own document is still there.
    expect(find.text('Catatan karangan'), findsOneWidget);
  });

  testWidgets('P-07 back during a save does not save or leave twice', (
    tester,
  ) async {
    final held = Completer<void>();
    await openLibrary(tester, slow: _SlowStore(db, farmId, held));
    await tapText(tester, l10n.libraryEmptyAdd);
    await tapText(tester, l10n.libraryPaste);
    await type(tester, l10n.libraryFieldName, 'Catatan');
    await type(tester, l10n.libraryFieldText, 'lantai kandang kering');
    await tester.ensureVisible(find.text(l10n.libraryImportSave));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryImportSave));
    await tester.tap(find.text(l10n.libraryImportSave), warnIfMissed: false);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(l10n.libraryImportSave), findsOneWidget);
    held.complete();
    await tester.pumpAndSettle();
    expect(await db.kbUserSourceDao.all(), hasLength(1));
    expect(find.text(l10n.libraryEnabled), findsOneWidget);
  });

  testWidgets('P-07 a source chip of a deleted document says so', (
    tester,
  ) async {
    usePhone(tester);
    final id = await save('Alas kandang dijaga kering memakai sekam.');
    final passage = Passage(
      store: KbStoreKind.user,
      chunkId: 'c',
      sourceId: id,
      title: 'Catatan karangan',
      publisher: null,
      year: null,
      heading: '',
      text: 'Alas kandang dijaga kering memakai sekam.',
      hash: 'h',
      kbVersion: null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => params()),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: SourceList([passage])),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Catatan karangan');
    expect(find.text(l10n.libraryOpen), findsOneWidget);
    expect(find.text(l10n.libraryDeletedSource), findsNothing);

    await store.delete(id);
    await tester.tap(find.text(l10n.libraryClose));
    await tester.pumpAndSettle();
    await tapText(tester, 'Catatan karangan');
    expect(find.text(l10n.libraryDeletedSource), findsOneWidget);
    expect(find.text(l10n.libraryOpen), findsNothing);
    expect(
      find.text('Alas kandang dijaga kering memakai sekam.'),
      findsOneWidget,
    );
  });
}
