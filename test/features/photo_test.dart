// M3 (T4-02, P-05) the photos attached to a question: what is added, what is
// refused and why, the limit of three, and that nothing is held once handed
// over.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/photo/photo_check.dart';
import 'package:sobat_bebek/features/chat/photo/photo_controller.dart';
import 'package:sobat_bebek/features/chat/photo/photo_source.dart';
import 'package:sobat_bebek/features/library/library_controller.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';

import '../support/chat_seed.dart' show photoRules;

class _Library extends LibraryController {
  _Library(super.ref, this.why);

  final LlmFailure? why;

  @override
  Future<LlmFailure?> cannotRead() async => why;
}

class _Source implements PhotoSource {
  _Source(this.photos, {this.denied = false});

  final List<Uint8List> photos;
  final bool denied;
  var asked = 0;
  var lastLimit = 0;
  var swept = 0;

  @override
  Future<void> dropLeftovers() async => swept++;

  @override
  Future<List<Uint8List>> pick(PhotoFrom from, {required int limit}) async {
    asked++;
    lastLimit = limit;
    if (denied) throw const PhotoDenied();
    return photos.take(limit).toList();
  }
}

Uint8List _bytes(int n) => Uint8List.fromList([n]);

void main() {
  late _Source source;

  ProviderContainer container({
    LlmFailure? why,
    PhotoProblem? rejecting,
    Set<int> rejected = const {},
  }) {
    final c = ProviderContainer(
      overrides: [
        photoRulesProvider.overrideWithValue(AsyncData(photoRules())),
        libraryControllerProvider.overrideWith((ref) => _Library(ref, why)),
        photoSourceProvider.overrideWithValue(source),
        photoCheckerProvider.overrideWithValue(
          (bytes, _) async => rejected.contains(bytes.first)
              ? PhotoRejected(rejecting!)
              : PhotoPassed(bytes),
        ),
      ],
    );
    addTearDown(c.dispose);
    // Kept alive: the screen watches it.
    c.listen(photoProvider, (_, _) {});
    return c;
  }

  Future<void> add(ProviderContainer c, {bool blocked = false}) => c
      .read(photoProvider.notifier)
      .add(PhotoFrom.gallery, explain: () async => true, blocked: blocked);

  test('M3 P-05 photos that pass are added, up to three', () async {
    source = _Source([_bytes(1), _bytes(2), _bytes(3), _bytes(4)]);
    final c = container();

    await add(c);
    expect(c.read(photoProvider).photos, hasLength(3));
    expect(source.lastLimit, 3);
    expect(c.read(photoProvider).notice, isNull);

    // A fourth is not asked for at all.
    await add(c);
    expect(source.asked, 1);
    expect(c.read(photoProvider).notice, PhotoNotice.tooMany);
    expect(c.read(photoProvider).photos, hasLength(3));
  });

  test(
    'M3 P-05 a blurry photo is refused with the reason, the rest stay',
    () async {
      source = _Source([_bytes(1), _bytes(2)]);
      final c = container(rejecting: PhotoProblem.blurry, rejected: {2});

      await add(c);

      expect(c.read(photoProvider).photos, [_bytes(1)]);
      expect(c.read(photoProvider).notice, PhotoNotice.blurry);
    },
  );

  test('M3 P-05 each reason has its own notice', () async {
    for (final (problem, notice) in [
      (PhotoProblem.dark, PhotoNotice.dark),
      (PhotoProblem.washedOut, PhotoNotice.washedOut),
      (PhotoProblem.tooSmall, PhotoNotice.tooSmall),
      (PhotoProblem.unreadable, PhotoNotice.unreadable),
    ]) {
      source = _Source([_bytes(1)]);
      final c = container(rejecting: problem, rejected: {1});
      await add(c);
      expect(c.read(photoProvider).photos, isEmpty);
      expect(c.read(photoProvider).notice, notice);
    }
  });

  test(
    'M3 R4 a blocked kandang takes no photo: the picker is not asked',
    () async {
      source = _Source([_bytes(1)]);
      final c = container();

      await add(c, blocked: true);

      expect(source.asked, 0);
      expect(c.read(photoProvider).photos, isEmpty);
    },
  );

  test('M3 no key and no calls left are said, with no picker', () async {
    for (final (why, notice) in [
      (LlmFailure.noKey, PhotoNotice.noKey),
      (LlmFailure.quota, PhotoNotice.quota),
    ]) {
      source = _Source([_bytes(1)]);
      final c = container(why: why);
      await add(c);
      expect(c.read(photoProvider).notice, notice);
      expect(source.asked, 0);
    }
  });

  test(
    'M3 a phone that says no: one notice, and typing is untouched',
    () async {
      source = _Source(const [], denied: true);
      final c = container();
      await add(c);
      expect(c.read(photoProvider).notice, PhotoNotice.denied);
      expect(c.read(photoProvider).photos, isEmpty);
    },
  );

  test('M3 the farmer may decline the notice of where photos go', () async {
    source = _Source([_bytes(1)]);
    final c = container();
    await c
        .read(photoProvider.notifier)
        .add(PhotoFrom.camera, explain: () async => false, blocked: false);
    expect(source.asked, 0);
  });

  test('M3 the notice of where photos go is read once', () async {
    source = _Source([_bytes(1)]);
    final c = container();
    var explained = 0;
    Future<bool> explain() async {
      explained++;
      return true;
    }

    for (var i = 0; i < 2; i++) {
      await c
          .read(photoProvider.notifier)
          .add(PhotoFrom.camera, explain: explain, blocked: false);
    }
    expect(explained, 1);
  });

  test(
    'M3 photos handed over are no longer held; restored if not taken',
    () async {
      source = _Source([_bytes(1), _bytes(2)]);
      final c = container();
      await add(c);

      final taken = c.read(photoProvider.notifier).take();
      expect(taken, hasLength(2));
      expect(c.read(photoProvider).photos, isEmpty);

      c.read(photoProvider.notifier).restore(taken);
      expect(c.read(photoProvider).photos, hasLength(2));
      c.read(photoProvider.notifier).remove(0);
      expect(c.read(photoProvider).photos, [_bytes(2)]);
    },
  );

  test('M3 a photo the phone kept for a killed app is dropped on opening', () {
    source = _Source(const []);
    container();
    expect(source.swept, 1);
  });

  test(
    'M3 the start sweeps only the picker copies of the cache folder',
    () async {
      final temp = await Directory.systemTemp.createTemp('sbphoto');
      addTearDown(() => temp.delete(recursive: true));
      const id = '0f8e4c1a-2b3d-4e5f-8a9b-0c1d2e3f4a5b';
      // A camera capture, and a gallery choice in its own folder.
      await File('${temp.path}/${id}1234.jpg').writeAsBytes([1]);
      await Directory('${temp.path}/$id').create();
      await File('${temp.path}/$id/IMG_1.jpg').writeAsBytes([1]);
      // Not the picker's: kept.
      await Directory('${temp.path}/voice_notes').create();
      await File('${temp.path}/notes.txt').writeAsString('x');
      await File('${temp.path}/$id.db').writeAsBytes([1]);
      await Directory('${temp.path}/$id-data').create();
      await File('${temp.path}/$id-data/rows.bin').writeAsBytes([1]);

      await clearPhotoCopies(temp);

      expect(
        [
          for (final e in temp.listSync())
            e.uri.pathSegments.where((s) => s.isNotEmpty).last,
        ]..sort(),
        ['$id.db', '$id-data', 'notes.txt', 'voice_notes']..sort(),
      );
    },
  );
}
