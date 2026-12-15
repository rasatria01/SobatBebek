// P2 (T4-01) voice notes: the microphone behind a small interface, so that the
// `record` package is touched in one place and tests record nothing.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

abstract interface class VoiceRecorder {
  /// Whether the microphone may be used; [request] asks the farmer's phone if
  /// it has not been asked. A refusal, however final, is just false.
  Future<bool> hasPermission({required bool request});

  /// Records mono 16-bit WAV at [sampleRate] into the file [path].
  Future<void> start(String path, {required int sampleRate});

  /// Ends the recording; the file is complete.
  Future<void> stop();

  /// Ends the recording and drops what was recorded.
  Future<void> cancel();

  /// An event when a recording ends or pauses without being asked to, as when
  /// a call or another app takes the microphone.
  Stream<void> get interruptions;
}

final voiceRecorderProvider = Provider<VoiceRecorder>(
  (ref) => PackageRecorder(),
);

/// The `record` package. Its recorder is made when it is needed and let go
/// after each recording, so that nothing holds the microphone in between.
class PackageRecorder implements VoiceRecorder {
  AudioRecorder? _recorder;
  StreamSubscription<RecordState>? _watch;
  final _interruptions = StreamController<void>.broadcast();

  @override
  Stream<void> get interruptions => _interruptions.stream;

  @override
  Future<bool> hasPermission({required bool request}) async {
    final recorder = _recorder ?? AudioRecorder();
    try {
      return await recorder.hasPermission(request: request);
    } finally {
      if (_recorder == null) await recorder.dispose();
    }
  }

  @override
  Future<void> start(String path, {required int sampleRate}) async {
    final recorder = _recorder ??= AudioRecorder();
    _watch ??= recorder.onStateChanged().listen((state) {
      if (state != RecordState.record) _interruptions.add(null);
    });
    await recorder.start(
      RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
      path: path,
    );
  }

  @override
  Future<void> stop() => _end((recorder) => recorder.stop());

  @override
  Future<void> cancel() => _end((recorder) => recorder.cancel());

  Future<void> _end(Future<void> Function(AudioRecorder) how) async {
    final recorder = _recorder;
    _recorder = null;
    // Our own ending is not an interruption.
    await _watch?.cancel();
    _watch = null;
    if (recorder == null) return;
    try {
      await how(recorder);
    } finally {
      await recorder.dispose();
    }
  }
}
