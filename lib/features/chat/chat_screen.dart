// O-02 (T3-08, D-4) chat screen: a question to SobatBebek, with a kandang or a
// photo attached to it. The vet message (R4) replaces any advice about a batch
// that must go there.
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
import '../../data/extraction_service.dart' show maxMessageRunes;
import '../../domain/orchestrator/planner.dart' show shownCohortNameOr;
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/voi.dart';
import '../../l10n/app_localizations.dart';
import '../cage/providers.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'attach_sheet.dart';
import 'bubbles.dart';
import 'chat_controller.dart';
import 'chat_service.dart';
import 'composer.dart';
import 'data_sheet.dart';
import 'kandang_sheet.dart';
import 'photo/photo_controller.dart';
import 'photo/photo_reply.dart';
import 'photo/photo_source.dart';
import 'providers.dart';
import 'replies.dart';
import 'vet_reply.dart';
import 'voice/voice_controller.dart';

class ChatScreen extends ConsumerStatefulWidget {
  /// Opened from a kandang or a case, [cageId] or [cohortId] is attached.
  const ChatScreen({this.cageId, this.cohortId, super.key});

  final String? cageId;
  final String? cohortId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _latest = GlobalKey();
  int? _shown;
  late String? _cageId = widget.cageId;

  /// The batch whose kandang is attached, until the farmer chooses one.
  late String? _cohortId = widget.cohortId;

  /// The box holds words from a voice note that the farmer has not sent yet.
  var _transcribed = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// R4: a reply that sends to the vet opens the signs screen, with what the
  /// message said ticked, or the referral itself.
  void _open(ChatEntry? reply) {
    if (!mounted || reply is! VetEntry) return;
    final VetEntry(:caseId, :flags) = reply;
    if (flags.isEmpty) {
      if (caseId != null) context.push('/cases/$caseId');
    } else {
      openSigns(
        GoRouter.of(context),
        Navigator.of(context),
        caseId: caseId,
        flags: flags,
      ).ignore();
    }
  }

  Future<void> _send(String? cageId) async {
    final text = _input.text;
    final voice = _transcribed;
    final photos = ref.read(photoProvider.notifier).take();
    _input.clear();
    ref.read(voiceProvider.notifier).clearNotice();
    setState(() => _transcribed = false);
    final reply = await ref
        .read(chatProvider.notifier)
        .send(text, cageId: cageId, photos: photos, voice: voice);
    // Not taken (a message is being taken already): the farmer keeps it.
    if (reply == null && mounted) {
      if (_input.text.isEmpty) _input.text = text;
      if (photos.isNotEmpty) ref.read(photoProvider.notifier).restore(photos);
    }
    _open(reply);
  }

  /// Puts the words of a voice note in the box, after what is written there,
  /// for the farmer to read and correct. Nothing is sent.
  void _insert(String words) {
    final before = _input.text.trim();
    final joined = before.isEmpty ? words : '$before $words';
    final text = String.fromCharCodes(joined.runes.take(maxMessageRunes));
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _transcribed = true);
  }

  /// [blocked]: the kandang attached is held, loading or not known to be clear.
  Future<void> _mic({required bool blocked}) =>
      ref.read(voiceProvider.notifier).start(_explainMic, blocked: blocked);

  /// Tells the farmer where a recording goes before the phone asks for the
  /// microphone.
  Future<bool> _explainMic() async {
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.voiceAskTitle),
            content: SingleChildScrollView(child: Text(l10n.voiceAskBody)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.voiceAskNo),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.voiceAskYes),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Tells the farmer where photos go before the first one is taken.
  Future<bool> _explainPhoto() async {
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.photoAskTitle),
            content: SingleChildScrollView(child: Text(l10n.photoAskBody)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.photoAskNo),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.photoAskYes),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// [held] and [loading]: the kandang attached has a danger sign, or its
  /// records are not read yet, so no photo is taken or sent (R4).
  Future<void> _attach({required bool held, required bool loading}) async {
    final blocked = held || loading;
    final why = held
        ? PhotoBlock.held
        : loading
        ? PhotoBlock.loading
        : ref.read(photoProvider).checking
        ? PhotoBlock.checking
        : null;
    final picked = await showAttachSheet(context, photoBlock: why);
    if (!mounted) return;
    switch (picked) {
      case Attachment.kandang:
        final cageId = await showKandangSheet(context);
        if (cageId == null || !mounted) return;
        setState(() {
          _cageId = cageId;
          _cohortId = null;
        });
      case Attachment.camera || Attachment.gallery:
        await ref
            .read(photoProvider.notifier)
            .add(
              picked == Attachment.camera
                  ? PhotoFrom.camera
                  : PhotoFrom.gallery,
              explain: _explainPhoto,
              blocked: blocked,
            );
      case null:
        break;
    }
  }

  Future<void> _answer(
    AdviceEntry entry,
    EvidenceId question,
    QuestionAnswer answer,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    ChatEntry? reply;
    try {
      reply = await ref
          .read(chatProvider.notifier)
          .answerQuestion(entry, question, answer);
    } catch (error) {
      Logger().error('answer not saved: ${error.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    _open(reply);
  }

  /// Shows the start of what was just added.
  void _follow(ChatState chat) {
    if (chat.entries.length == _shown) return;
    _shown = chat.entries.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _latest.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(voiceProvider.select((v) => v.ready), (_, words) {
      if (words == null) return;
      _insert(words);
      ref.read(voiceProvider.notifier).taken();
    });
    ref.listen(voiceProvider.select((v) => v.phase), (before, now) {
      // Said once at each end, since the timer is not read out every second.
      final said = switch ((before, now)) {
        (VoicePhase.idle || null, VoicePhase.recording) =>
          l10n.voiceAnnounceStart,
        (VoicePhase.recording, _) => l10n.voiceAnnounceEnd,
        _ => null,
      };
      if (said != null) {
        SemanticsService.sendAnnouncement(
          View.of(context),
          said,
          Directionality.of(context),
        ).ignore();
      }
    });
    final voice = ref.watch(voiceProvider);
    final photo = ref.watch(photoProvider);
    final fuller = ref.watch(chatProvider).value?.fuller ?? false;
    final saving = ref.watch(chatModeProvider(fuller)).value?.saving ?? false;
    // Only a kandang with a batch is attached.
    final data = ref.watch(cageDataProvider).value;
    final stay = data?.placements
        .where(
          (p) =>
              _cageId != null ? p.cageId == _cageId : p.cohortId == _cohortId,
        )
        .firstOrNull;
    final cage = data?.everyCage[stay?.cageId];
    final flags = ref.watch(vetFlagsProvider).value;
    // Opened with a kandang while its data is still being read: a question
    // must not go out unattached, so sending waits.
    final loading = (_cageId ?? _cohortId) != null && data == null;
    final kandang = cage != null
        ? (
            name: shownCohortNameOr(
              cage.name,
              ref.watch(blocklistProvider).value,
              l10n.chatKandang,
            ),
            // R4: not known to be clear is held.
            held: flags?.covers(stay!.cohortId) ?? true,
            loading: false,
          )
        : loading
        ? (name: l10n.chatKandang, held: false, loading: true)
        : null;
    return whenReady(context, ref.watch(chatProvider), (chat) {
      _follow(chat);
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.chatTitle),
          actions: [
            if (saving)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Chip(label: Text(l10n.aiSaving)),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // Not lazy: the history is short.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (chat.entries.isEmpty) Text(l10n.chatEmpty),
                      for (final (i, entry) in chat.entries.indexed)
                        _latestOf(
                          i == chat.entries.length - 1,
                          _entry(entry, chat.busy),
                        ),
                      if (chat.busy) ...[
                        const LinearProgressIndicator(),
                        Semantics(
                          liveRegion: true,
                          child: Text(l10n.chatWorking),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Composer(
                input: _input,
                kandang: kandang,
                photos: photo.photos,
                photoNotice: photo.notice,
                alsoRejected: photo.alsoRejected,
                checkingPhoto: photo.checking,
                busy: chat.busy,
                voice: voice,
                maxVoiceSeconds:
                    ref.watch(voiceRulesProvider).value?.maxSeconds ?? 60,
                transcribed: _transcribed,
                onMic: () => _mic(
                  blocked: kandang?.held == true || kandang?.loading == true,
                ),
                onStopVoice: ref.read(voiceProvider.notifier).stop,
                onCancelVoice: ref.read(voiceProvider.notifier).cancel,
                onAttach: () => _attach(
                  held: kandang?.held == true,
                  loading: kandang?.loading == true,
                ),
                onShowData: () => showDataSheet(
                  context,
                  cageId: cage!.id,
                  cageName: kandang!.name,
                  held: kandang.held,
                ),
                onDropKandang: () => setState(() {
                  _cageId = null;
                  _cohortId = null;
                }),
                onDropPhoto: ref.read(photoProvider.notifier).remove,
                onSend: () => _send(cage?.id),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// [child] in its place; the latest is scrolled to and read out.
  Widget _latestOf(bool latest, Widget child) => Padding(
    key: latest ? _latest : null,
    padding: const EdgeInsets.only(bottom: 20),
    child: Semantics(container: true, liveRegion: latest, child: child),
  );

  Widget _entry(ChatEntry entry, bool busy) {
    if (entry is FarmerEntry) return FarmerBubble(entry);
    // R4: what is about a batch gives way to the vet.
    Widget about(String? cohortId, Widget child) =>
        cohortId == null ? child : Unreferred(cohortId, child: child);
    return FromSobatBebek(
      child: switch (entry) {
        FarmerEntry() => const SizedBox.shrink(),
        NoteEntry(:final note) => Note(note),
        PhotoEntry() => PhotoReply(entry),
        VetEntry() => VetReply(entry),
        PastAdviceEntry(:final cohortId) => about(cohortId, PastReply(entry)),
        ReplyEntry(:final cohortId) => about(cohortId, Reply(entry)),
        AdviceEntry() => about(
          entry.cohortId,
          Advice(entry, onAnswer: busy ? null : (q, a) => _answer(entry, q, a)),
        ),
      },
    );
  }
}
