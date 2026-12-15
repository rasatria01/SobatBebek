// O-02 (T3-08, D-4) chat screen: a question to SobatBebek, with a kandang or a
// photo attached to it. The vet message (R4) replaces any advice about a batch
// that must go there.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logger.dart';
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
import 'photo_picker.dart';
import 'providers.dart';
import 'replies.dart';
import 'vet_reply.dart';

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
  var _photo = false;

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
    final photo = _photo;
    _input.clear();
    setState(() => _photo = false);
    final reply = await ref
        .read(chatProvider.notifier)
        .send(text, cageId: cageId, photo: photo);
    // Not taken (a message is being taken already): the farmer keeps it.
    if (reply == null && mounted) {
      if (_input.text.isEmpty) _input.text = text;
      if (photo) setState(() => _photo = true);
    }
    _open(reply);
  }

  Future<void> _attach() async {
    final picked = await showAttachSheet(context);
    if (!mounted) return;
    switch (picked) {
      case Attachment.kandang:
        final cageId = await showKandangSheet(context);
        if (cageId == null || !mounted) return;
        setState(() {
          _cageId = cageId;
          _cohortId = null;
        });
      case Attachment.photo:
        try {
          if (await ref.read(chatPhotoPickerProvider)() && mounted) {
            setState(() => _photo = true);
          }
        } catch (error) {
          // The type only: a fault can quote the file.
          Logger().warn('photo not picked: ${error.runtimeType}');
        }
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
                photo: _photo,
                busy: chat.busy,
                onAttach: _attach,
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
                onDropPhoto: () => setState(() => _photo = false),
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
