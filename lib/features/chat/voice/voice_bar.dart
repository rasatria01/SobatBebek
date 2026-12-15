// P2 (T4-01) voice notes: what the composer shows while a recording is made or
// transcribed, and the words of a notice when there is none.
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'voice_controller.dart';

String _clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// The recording row: cancel, the time against the limit, and stop.
class VoiceBar extends StatelessWidget {
  const VoiceBar({
    required this.state,
    required this.maxSeconds,
    required this.onStop,
    required this.onCancel,
    super.key,
  });

  final VoiceState state;
  final int maxSeconds;
  final VoidCallback onStop;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recording = state.phase == VoicePhase.recording;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.voiceCancel,
                icon: const Icon(Icons.close),
                onPressed: onCancel,
              ),
              Expanded(
                // A steady label, with the time as its value, so that the
                // reader is not interrupted every second.
                child: Semantics(
                  liveRegion: !recording,
                  label: recording ? l10n.voiceRecordingLabel : null,
                  value: recording
                      ? l10n.voiceRecording(
                          _clock(state.seconds),
                          _clock(maxSeconds),
                        )
                      : null,
                  excludeSemantics: recording,
                  child: Row(
                    children: [
                      if (recording) ...[
                        Icon(
                          Icons.fiber_manual_record,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            l10n.voiceRecording(
                              _clock(state.seconds),
                              _clock(maxSeconds),
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l10n.voiceTranscribing)),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton.filled(
                tooltip: l10n.voiceStop,
                icon: const Icon(Icons.stop),
                onPressed: recording ? onStop : null,
              ),
            ],
          ),
          Text(l10n.voiceSentNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

String voiceNoticeText(AppLocalizations l10n, VoiceNotice notice) =>
    switch (notice) {
      VoiceNotice.noKey => l10n.voiceNoKey,
      VoiceNotice.keyRejected => l10n.voiceKeyRejected,
      VoiceNotice.quota => l10n.voiceQuota,
      VoiceNotice.offline => l10n.voiceOffline,
      VoiceNotice.denied => l10n.voiceDenied,
      VoiceNotice.noStart => l10n.voiceNoStart,
      VoiceNotice.empty => l10n.voiceEmpty,
      VoiceNotice.failed => l10n.voiceFailed,
      VoiceNotice.interrupted => l10n.voiceInterrupted,
      VoiceNotice.stopped => l10n.voiceStopped,
    };
