// M3 (T4-02, M-04): what the photos of a question showed, in the farmer's words:
// the signs of the fixed list, sure ones apart from "belum pasti". Only list
// words are shown, never the model's own. The line about the vet is always
// there: health cannot be judged from a photo.
import 'package:material_ui/material_ui.dart';

import '../../../domain/photo/photo_signs.dart';
import '../../../l10n/app_localizations.dart';
import '../../../llm/llm_provider.dart';
import '../chat_service.dart';
import 'photo_text.dart';

class PhotoReply extends StatelessWidget {
  const PhotoReply(this.entry, {super.key});

  final PhotoEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final reading = entry.reading;
    final visible = reading?.visible ?? const <SeenSign>[];
    final unsure = reading?.unsure ?? const <SeenSign>[];
    Widget list(String title, List<SeenSign> signs) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.titleSmall),
        for (final s in signs)
          if (photoSignText(l10n, s.code) case final words?) Text('• $words'),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reading == null)
          Text(switch (entry.failure) {
            LlmFailure.noKey => l10n.photoNoKey,
            LlmFailure.quota => l10n.photoQuota,
            LlmFailure.keyRejected => l10n.photoNotReadKey,
            LlmFailure.network => l10n.photoNotReadOffline,
            _ => l10n.photoNotRead,
          })
        else ...[
          if (visible.isEmpty && unsure.isEmpty) Text(l10n.photoNothing),
          if (visible.isNotEmpty) list(l10n.photoSeenTitle, visible),
          if (unsure.isNotEmpty) ...[
            if (visible.isNotEmpty) const SizedBox(height: 8),
            list(l10n.photoUnsureTitle, unsure),
          ],
          if (visible.isNotEmpty || unsure.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.photoSeenNote, style: theme.bodySmall),
          ],
          if (visible.isNotEmpty && !entry.kandang) ...[
            const SizedBox(height: 8),
            Text(l10n.photoAttachKandang),
          ],
        ],
        const SizedBox(height: 8),
        Text(l10n.photoVet),
      ],
    );
  }
}
