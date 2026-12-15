// P2 (T4-01) voice notes: records up to 60 s, has the words made out by the
// model (Flash-Lite, the farmer's key, one request) and hands them to the chat
// box to be read and corrected. Nothing is asked of the chat from here: what
// the farmer sends goes the way typed words go. The file lives in the temporary
// folder only and is deleted as soon as it is read, or on cancel, error or
// leaving the screen. The transcript is untrusted text.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart'
    show AppLifecycleState, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger.dart';
import '../../../core/result.dart';
import '../../../data/extraction_service.dart' show maxMessageRunes;
import '../../../domain/safety/blocklist.dart';
import '../../../domain/voice/voice_rules.dart';
import '../../../llm/app_llm.dart';
import '../../../llm/llm_provider.dart';
import '../../../llm/prompts/transcribe_v1.dart';
import '../../library/library_controller.dart';
import '../../record/providers.dart';
import '../../settings/ai/providers.dart';
import 'voice_files.dart';
import 'voice_recorder.dart';

const transcribeRulesAsset = 'assets/params/transcribe_v1.json';

final voiceRulesProvider = FutureProvider<VoiceRules>(
  (ref) async => VoiceRules.fromJson(
    jsonDecode(await rootBundle.loadString(transcribeRulesAsset))
        as Map<String, dynamic>,
  ),
);

enum VoicePhase { idle, recording, transcribing }

/// Why a recording gave no words, or could not be made.
enum VoiceNotice {
  noKey,
  keyRejected,
  quota,
  offline,
  denied,
  noStart,
  empty,
  failed,
  interrupted,
  stopped,
}

class VoiceState {
  const VoiceState({
    this.phase = VoicePhase.idle,
    this.seconds = 0,
    this.notice,
    this.ready,
  });

  final VoicePhase phase;

  /// Length of the recording so far.
  final int seconds;
  final VoiceNotice? notice;

  /// The transcript waiting to be put in the text box; see [VoiceController.taken].
  final String? ready;
}

final voiceProvider = NotifierProvider.autoDispose<VoiceController, VoiceState>(
  VoiceController.new,
);

class VoiceController extends Notifier<VoiceState> with WidgetsBindingObserver {
  Timer? _timer;
  File? _file;
  var _alive = true;
  late VoiceRecorder _recorder;
  VoiceRules? _rules;

  /// A start is waiting on the farmer or the phone.
  var _starting = false;

  /// Counts recordings and cancels: an answer for an older one is dropped.
  var _run = 0;

  @override
  VoiceState build() {
    _alive = true;
    _recorder = ref.read(voiceRecorderProvider);
    final recorder = _recorder;
    WidgetsBinding.instance.addObserver(this);
    final watch = recorder.interruptions.listen(
      (_) => _end(VoiceNotice.interrupted),
    );
    // Leaving the screen ends a recording and deletes it.
    ref.onDispose(() {
      _alive = false;
      _timer?.cancel();
      watch.cancel().ignore();
      WidgetsBinding.instance.removeObserver(this);
      if (_file != null) {
        recorder
            .cancel()
            .then((_) => _drop(), onError: (_) => _drop())
            .ignore();
      }
    });
    return const VoiceState();
  }

  /// A recording does not go on in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle != AppLifecycleState.resumed) _end(VoiceNotice.interrupted);
  }

  /// Starts recording if the key, the quota and the microphone allow it, else
  /// says why not. [explain] shows the farmer where the recording goes before
  /// the phone asks for the microphone; false: not now. [blocked]: the kandang
  /// attached is held or not known to be clear, so nothing is recorded or sent
  /// (R4).
  Future<void> start(
    Future<bool> Function() explain, {
    required bool blocked,
  }) async {
    if (blocked || state.phase != VoicePhase.idle || _starting) return;
    _starting = true;
    try {
      await _start(explain);
    } finally {
      _starting = false;
    }
  }

  Future<void> _start(Future<bool> Function() explain) async {
    state = const VoiceState();
    final why = await ref.read(libraryControllerProvider).cannotRead();
    if (!_alive) return;
    if (why != null) {
      return _say(
        why == LlmFailure.noKey ? VoiceNotice.noKey : VoiceNotice.quota,
      );
    }
    final recorder = _recorder;
    final VoiceRules rules;
    try {
      if (!await recorder.hasPermission(request: false)) {
        if (!_alive || !await explain() || !_alive) return;
        if (!await recorder.hasPermission(request: true)) {
          return _say(VoiceNotice.denied);
        }
      }
      if (!_alive) return;
      rules = await ref.read(voiceRulesProvider.future);
      final folder = await ref.read(voiceFolderProvider)();
      await folder.create(recursive: true);
      // Nothing is started for a screen that is gone: the microphone would
      // stay on.
      if (!_alive) return;
      _file = File('${folder.path}/note.wav');
      await recorder.start(_file!.path, sampleRate: rules.sampleRate);
    } catch (error) {
      if (_alive) Logger().warn('recording not started: ${error.runtimeType}');
      await _release(recorder);
      return _say(VoiceNotice.noStart);
    }
    if (!_alive) return _release(recorder);
    _rules = rules;
    final run = ++_run;
    state = const VoiceState(phase: VoicePhase.recording);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (run != _run) return;
      final seconds = state.seconds + 1;
      state = VoiceState(phase: VoicePhase.recording, seconds: seconds);
      if (seconds >= rules.maxSeconds) stop().ignore();
    });
  }

  /// Ends the recording and has it transcribed; the words come as [VoiceState.ready].
  Future<void> stop() async {
    final rules = _rules;
    if (state.phase != VoicePhase.recording || rules == null) return;
    _timer?.cancel();
    final seconds = state.seconds;
    final run = ++_run;
    bool current() => _alive && run == _run;
    state = const VoiceState(phase: VoicePhase.transcribing);
    try {
      await _recorder.stop();
      final audio = current() ? await _read(rules) : null;
      // Read: the file is no longer needed, and not kept while the call waits.
      await _drop();
      if (!current()) return;
      if (!rules.longEnough(seconds)) return _say(VoiceNotice.empty);
      if (audio == null) return _say(VoiceNotice.failed);
      await _transcribe(audio, rules, current);
    } catch (error) {
      if (_alive) Logger().error('voice note failed: ${error.runtimeType}');
      await _drop();
      if (current()) _say(VoiceNotice.failed);
    }
  }

  /// Drops the recording, or the wait for its words: what the service
  /// answers for it later is not used.
  Future<void> cancel() => _end(null);

  /// Ends what is going on at once, so that a stop cannot send it, then
  /// drops the file; [notice] says why, if the farmer did not ask.
  Future<void> _end(VoiceNotice? notice) async {
    if (!_alive || state.phase == VoicePhase.idle) return;
    final recording = state.phase == VoicePhase.recording;
    _timer?.cancel();
    _run++;
    state = VoiceState(notice: notice);
    if (!recording) return;
    await _release(_recorder);
  }

  /// Stops the microphone and deletes the file.
  Future<void> _release(VoiceRecorder recorder) async {
    try {
      await recorder.cancel();
    } catch (error) {
      Logger().warn('recording not cancelled: ${error.runtimeType}');
    }
    await _drop();
  }

  /// The chat box has the transcript.
  void taken() => state = const VoiceState();

  /// The notice is read, as when a message is sent.
  void clearNotice() {
    if (state.phase == VoicePhase.idle && state.notice != null) {
      state = const VoiceState();
    }
  }

  /// The recording, or null if it is missing, empty or too big to send.
  Future<Uint8List?> _read(VoiceRules rules) async {
    final file = _file;
    if (file == null || !await file.exists()) return null;
    return rules.fitsSize(await file.length()) ? file.readAsBytes() : null;
  }

  Future<void> _transcribe(
    Uint8List audio,
    VoiceRules rules,
    bool Function() current,
  ) async {
    final guard = await ref.read(quotaGuardProvider.future);
    if (!current()) return;
    final llm = appLlm(
      guard,
      adapter: ref.read(llmAdapterProvider),
      maxRequests: 1,
    );
    final reply = await llm.transcribeAudio(
      instruction: transcribeInstruction,
      audio: audio,
      mimeType: rules.mime,
      schema: transcribeSchema,
      refId: ref.read(databaseProvider).ids.next(),
    );
    if (!current()) return;
    switch (reply) {
      case Err(:final error):
        _say(switch (error) {
          LlmFailure.noKey => VoiceNotice.noKey,
          LlmFailure.keyRejected => VoiceNotice.keyRejected,
          LlmFailure.quota => VoiceNotice.quota,
          LlmFailure.network => VoiceNotice.offline,
          _ => VoiceNotice.failed,
        });
      case Ok(:final value):
        final raw = parseTranscript(value.value);
        if (raw == null) return _say(VoiceNotice.failed);
        final text = cleanTranscript(raw, rules, maxChars: maxMessageRunes);
        if (text == null) return _say(VoiceNotice.empty);
        // The words are the model's: what the blocklist refuses is not put on
        // screen, as with a document's text.
        final blocklist = await ref.read(blocklistProvider.future);
        if (!current()) return;
        if (blocklist.refusesImported(text) || Blocklist.hasLookalike(text)) {
          return _say(VoiceNotice.stopped);
        }
        state = VoiceState(ready: text);
    }
  }

  void _say(VoiceNotice notice) {
    if (_alive) state = VoiceState(notice: notice);
  }

  /// Deletes the recording. A file another program holds for a moment (a
  /// virus scan) is tried once more; what is left is swept at the next start.
  Future<void> _drop() async {
    final file = _file;
    _file = null;
    if (file == null) return;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        if (await file.exists()) await file.delete();
        return;
      } catch (error) {
        Logger().warn('recording not deleted: ${error.runtimeType}');
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }
  }
}
