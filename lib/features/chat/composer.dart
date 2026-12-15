// O-02 (D-4): where a question is written, with what is attached to it above:
// "+" on the left, send on the right.
import 'package:material_ui/material_ui.dart';

import '../../data/extraction_service.dart' show maxMessageRunes;
import '../../l10n/app_localizations.dart';
import 'voice/voice_bar.dart';
import 'voice/voice_controller.dart';

/// The kandang attached; [held] has a danger sign, or is not known not to;
/// [loading]: its records are not read yet, so nothing can be sent.
typedef AttachedKandang = ({String name, bool held, bool loading});

class Composer extends StatelessWidget {
  const Composer({
    required this.input,
    required this.kandang,
    required this.photo,
    required this.busy,
    required this.voice,
    required this.maxVoiceSeconds,
    required this.transcribed,
    required this.onAttach,
    required this.onShowData,
    required this.onDropKandang,
    required this.onDropPhoto,
    required this.onSend,
    required this.onMic,
    required this.onStopVoice,
    required this.onCancelVoice,
    super.key,
  });

  final TextEditingController input;
  final AttachedKandang? kandang;
  final bool photo;
  final bool busy;

  /// A voice note being recorded or transcribed, or why there is none.
  final VoiceState voice;
  final int maxVoiceSeconds;

  /// The box holds words from a voice note, to be checked before sending.
  final bool transcribed;
  final VoidCallback onAttach;
  final VoidCallback onShowData;
  final VoidCallback onDropKandang;
  final VoidCallback onDropPhoto;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final VoidCallback onStopVoice;
  final VoidCallback onCancelVoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Little room is left above a keyboard.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (kandang != null || photo)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  if (kandang case final k?)
                    InputChip(
                      avatar: k.loading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              k.held
                                  ? Icons.warning_amber
                                  : Icons.home_outlined,
                            ),
                      label: Text(
                        k.loading
                            ? l10n.chatChipLoading
                            : k.held
                            ? l10n.chatChipHeld(k.name)
                            : l10n.chatChip(k.name),
                      ),
                      tooltip: l10n.chatShowData,
                      onPressed: k.loading ? null : onShowData,
                      deleteButtonTooltipMessage: l10n.chatDropKandang,
                      onDeleted: onDropKandang,
                    ),
                  if (photo)
                    InputChip(
                      avatar: const Icon(Icons.image_outlined),
                      label: Text(l10n.chatPhotoChip),
                      deleteButtonTooltipMessage: l10n.chatDropPhoto,
                      onDeleted: onDropPhoto,
                    ),
                ],
              ),
            ),
          // Not while recording: the note under the bar says where it goes.
          if (kandang case final k?
              when k.held && !typing && voice.phase == VoicePhase.idle)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                l10n.chatHeldNothingSent(k.name),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (voice.notice case final notice?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  voiceNoticeText(l10n, notice),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          if (transcribed)
            ValueListenableBuilder(
              valueListenable: input,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        l10n.voiceCheck,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
            ),
          if (voice.phase != VoicePhase.idle)
            VoiceBar(
              state: voice,
              maxSeconds: maxVoiceSeconds,
              onStop: onStopVoice,
              onCancel: onCancelVoice,
            )
          else
            Row(
              children: [
                IconButton(
                  tooltip: l10n.chatAttach,
                  icon: const Icon(Icons.add),
                  onPressed: onAttach,
                ),
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: typing ? 2 : 4,
                    maxLength: maxMessageRunes,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.chatInput,
                      counterText: '',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.voiceMic,
                  icon: const Icon(Icons.mic_none),
                  // R4: a held kandang sends nothing, a recording included.
                  onPressed:
                      busy || kandang?.loading == true || kandang?.held == true
                      ? null
                      : onMic,
                ),
                ValueListenableBuilder(
                  valueListenable: input,
                  builder: (context, value, _) => IconButton(
                    tooltip: l10n.chatSend,
                    icon: const Icon(Icons.send),
                    onPressed:
                        busy ||
                            kandang?.loading == true ||
                            value.text.trim().isEmpty && !photo
                        ? null
                        : onSend,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
