// M3 (T4-02, P-05): the photos attached to the question being written. A photo
// is taken or chosen, checked on the phone (blur, brightness, size) and turned
// into a clean JPEG with no EXIF before it is kept here, in memory only: never
// in the database, a backup, a log or a file. Nothing is sent from here; the
// photos go with the question when the farmer sends it. Leaving the chat drops
// them.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger.dart';
import '../../../domain/photo/photo_check.dart';
import '../../../domain/photo/photo_rules.dart';
import '../../../llm/llm_provider.dart';
import '../../library/library_controller.dart';
import 'photo_source.dart';
import 'photo_thumb.dart';

const photoRulesAsset = 'assets/params/photo_v1.json';

final photoRulesProvider = FutureProvider<PhotoRules>(
  (ref) async => PhotoRules.fromJson(
    jsonDecode(await rootBundle.loadString(photoRulesAsset))
        as Map<String, dynamic>,
  ),
);

/// Runs the check; off the main isolate, since it decodes a whole picture.
typedef PhotoChecker = Future<PhotoCheck> Function(Uint8List, PhotoRules);

final photoCheckerProvider = Provider<PhotoChecker>(
  (ref) =>
      (bytes, rules) => compute(_check, (bytes, rules)),
);

PhotoCheck _check((Uint8List, PhotoRules) arguments) =>
    checkPhoto(arguments.$1, arguments.$2);

/// Why a photo was not added, or could not be.
enum PhotoNotice {
  noKey,
  quota,
  denied,
  failed,
  tooMany,
  blurry,
  dark,
  washedOut,
  tooSmall,
  unreadable,

  /// A photo taken just before the app was closed was dropped unfinished.
  lost,
}

class PhotoState {
  const PhotoState({
    this.photos = const [],
    this.checking = false,
    this.notice,
    this.alsoRejected = 0,
  });

  /// The cleaned photos, in the order they were added.
  final List<Uint8List> photos;
  final bool checking;
  final PhotoNotice? notice;

  /// How many more photos were refused than [notice] (the first reason) says.
  final int alsoRejected;
}

final photoProvider = NotifierProvider.autoDispose<PhotoController, PhotoState>(
  PhotoController.new,
);

class PhotoController extends Notifier<PhotoState> {
  var _alive = true;

  /// Counts what was dropped: a photo checked for an older state is not added.
  var _run = 0;
  var _explained = false;

  @override
  PhotoState build() {
    _alive = true;
    ref.onDispose(() => _alive = false);
    // A photo the phone kept for an app that was killed during capture.
    ref.read(photoSourceProvider).dropLeftovers().then((dropped) {
      if (dropped && _alive && state.notice == null && !state.checking) {
        state = PhotoState(photos: state.photos, notice: PhotoNotice.lost);
      }
    }).ignore();
    return const PhotoState();
  }

  /// Takes or chooses photos, up to what is left of the allowed number, and
  /// adds those that pass the check. [explain] tells the farmer where photos go
  /// and to keep people out of the frame, once before the first (false: not
  /// now). [blocked]: the kandang attached is held or not known to be clear,
  /// so no photo is taken or sent (R4).
  Future<void> add(
    PhotoFrom from, {
    required Future<bool> Function() explain,
    required bool blocked,
  }) async {
    if (blocked || state.checking) return;
    final rules = await ref.read(photoRulesProvider.future);
    final left = rules.maxPhotos - state.photos.length;
    if (left < 1) return _say(PhotoNotice.tooMany);
    final why = await ref.read(libraryControllerProvider).cannotRead();
    if (!_alive) return;
    if (why != null) {
      return _say(
        why == LlmFailure.noKey ? PhotoNotice.noKey : PhotoNotice.quota,
      );
    }
    if (!_explained) {
      if (!await explain() || !_alive) return;
      _explained = true;
    }
    final run = ++_run;
    state = PhotoState(photos: state.photos, checking: true);
    try {
      final picked = await ref
          .read(photoSourceProvider)
          .pick(from, limit: left, maxSide: rules.maxSide * 2);
      final checker = ref.read(photoCheckerProvider);
      final added = <Uint8List>[];
      // The first reason is the one told; the rest are counted.
      PhotoNotice? notice;
      var refused = 0;
      for (final bytes in picked) {
        final result = await checker(bytes, rules);
        if (!_alive || run != _run) return;
        switch (result) {
          case PhotoPassed(:final jpeg):
            added.add(jpeg);
          case PhotoRejected(:final problem):
            notice ??= _noticeOf(problem);
            refused++;
        }
      }
      state = PhotoState(
        photos: [...state.photos, ...added],
        notice: notice,
        alsoRejected: refused > 1 ? refused - 1 : 0,
      );
    } on PhotoDenied {
      if (_alive && run == _run) {
        state = PhotoState(photos: state.photos, notice: PhotoNotice.denied);
      }
    } catch (error) {
      // The type only: a fault can quote the file.
      Logger().warn('photo not taken: ${error.runtimeType}');
      if (_alive && run == _run) {
        state = PhotoState(photos: state.photos, notice: PhotoNotice.failed);
      }
    }
  }

  /// Not while photos are being checked: the batch in hand is not dropped
  /// behind the farmer's back, and no second pick starts under it.
  void remove(int index) {
    if (state.checking || index < 0 || index >= state.photos.length) return;
    _run++;
    forgetThumbs([state.photos[index]]);
    state = PhotoState(photos: [...state.photos]..removeAt(index));
  }

  /// The photos go with a question: they are handed over and no longer held.
  List<Uint8List> take() {
    final photos = state.photos;
    _run++;
    forgetThumbs(photos);
    state = const PhotoState();
    return photos;
  }

  /// The question was not taken: the farmer keeps the photos.
  void restore(List<Uint8List> photos) => state = PhotoState(photos: photos);

  void clearNotice() {
    if (state.notice != null && !state.checking) {
      state = PhotoState(photos: state.photos);
    }
  }

  void _say(PhotoNotice notice) {
    if (_alive) state = PhotoState(photos: state.photos, notice: notice);
  }

  PhotoNotice _noticeOf(PhotoProblem problem) => switch (problem) {
    PhotoProblem.blurry => PhotoNotice.blurry,
    PhotoProblem.dark => PhotoNotice.dark,
    PhotoProblem.washedOut => PhotoNotice.washedOut,
    PhotoProblem.tooSmall => PhotoNotice.tooSmall,
    PhotoProblem.unreadable => PhotoNotice.unreadable,
  };
}
