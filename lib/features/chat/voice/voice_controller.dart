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
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger.dart';
import '../../../core/result.dart';
import '../../../data/extraction_service.dart' show maxMessageRunes;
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

class VoiceController extends Notifier<VoiceState> {
  Timer? _timer;
  File? _file;
  var _alive = true;

  /// A start is waiting on the farmer or the phone.
  var _starting = false;

  @override
  VoiceState build() {
    _alive = true;
    final recorder = ref.read(voiceRecorderProvider);
    // Leaving the screen ends a recording and deletes it.
    ref.onDispose(() {
      _alive = false;
      _timer?.cancel();
      if (_file != null) {
        recorder
            .cancel()
            .then((_) => _drop(), onError: (_) => _drop())
            .ignore();
      }
    });
    return const VoiceState();
  }

  /// Starts recording if the key, the quota and the microphone allow it, else
  /// says why not. [explain] shows the farmer where the recording goes before
  /// the phone asks for the microphone; false: not now.
  Future<void> start(Future<bool> Function() explain) async {
    if (state.phase != VoicePhase.idle || _starting) return;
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
    if (why != null) {
      return _say(
        why == LlmFailure.noKey ? VoiceNotice.noKey : VoiceNotice.quota,
      );
    }
    final recorder = ref.read(voiceRecorderProvider);
    final VoiceRules rules;
    try {
      if (!await recorder.hasPermission(request: false)) {
        if (!await explain()) return;
        if (!await recorder.hasPermission(request: true)) {
          return _say(VoiceNotice.denied);
        }
      }
      rules = await ref.read(voiceRulesProvider.future);
      final folder = await ref.read(voiceFolderProvider)();
      await folder.create(recursive: true);
      _file = File('${folder.path}/note.wav');
      await recorder.start(_file!.path, sampleRate: rules.sampleRate);
    } catch (error) {
      Logger().warn('recording not started: ${error.runtimeType}');
      await _drop();
      return _say(VoiceNotice.noStart);
    }
    if (!_alive) return _drop();
    state = const VoiceState(phase: VoicePhase.recording);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final seconds = state.seconds + 1;
      state = VoiceState(phase: VoicePhase.recording, seconds: seconds);
      if (seconds >= rules.maxSeconds) stop().ignore();
    });
  }

  /// Ends the recording and has it transcribed; the words come as [VoiceState.ready].
  Future<void> stop() async {
    if (state.phase != VoicePhase.recording) return;
    _timer?.cancel();
    final seconds = state.seconds;
    state = const VoiceState(phase: VoicePhase.transcribing);
    try {
      final rules = await ref.read(voiceRulesProvider.future);
      await ref.read(voiceRecorderProvider).stop();
      final audio = await _read(rules);
      // Read: the file is no longer needed, and not kept while the call waits.
      await _drop();
      if (!rules.longEnough(seconds)) return _say(VoiceNotice.empty);
      if (audio == null) return _say(VoiceNotice.failed);
      await _transcribe(audio, rules);
    } catch (error) {
      Logger().error('voice note failed: ${error.runtimeType}');
      await _drop();
      _say(VoiceNotice.failed);
    }
  }

  /// Drops the recording.
  Future<void> cancel() async {
    if (state.phase == VoicePhase.transcribing) return;
    _timer?.cancel();
    try {
      await ref.read(voiceRecorderProvider).cancel();
    } catch (error) {
      Logger().warn('recording not cancelled: ${error.runtimeType}');
    }
    await _drop();
    if (_alive) state = const VoiceState();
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

  Future<void> _transcribe(Uint8List audio, VoiceRules rules) async {
    final guard = await ref.read(quotaGuardProvider.future);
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
    if (!_alive) return;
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
        text == null
            ? _say(VoiceNotice.empty)
            : state = VoiceState(ready: text);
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
