// O-02 (D-4, M3): "Lampirkan": a kandang or photos (camera or gallery) for the
// question, and the switch for a fuller answer. Photos are off while the kandang
// attached has a danger sign (R4).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'chat_controller.dart';
import 'sheet_header.dart';

enum Attachment { kandang, camera, gallery }

/// Null if the sheet was closed.
Future<Attachment?> showAttachSheet(
  BuildContext context, {
  required bool photoBlocked,
}) => showChatSheet<Attachment>(
  context,
  (context) => _AttachSheet(photoBlocked: photoBlocked),
);

class _AttachSheet extends ConsumerWidget {
  const _AttachSheet({required this.photoBlocked});

  /// The kandang attached is held, or not known to be clear.
  final bool photoBlocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(l10n.chatAttach),
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: Text(l10n.chatAttachKandang),
          subtitle: Text(l10n.chatAttachKandangHelp),
          onTap: () => Navigator.of(context).pop(Attachment.kandang),
        ),
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l10n.chatAttachCamera),
          subtitle: Text(
            photoBlocked ? l10n.chatPhotoHeld : l10n.chatAttachPhotoHelp,
          ),
          enabled: !photoBlocked,
          onTap: () => Navigator.of(context).pop(Attachment.camera),
        ),
        ListTile(
          leading: const Icon(Icons.image_outlined),
          title: Text(l10n.chatAttachPhoto),
          enabled: !photoBlocked,
          onTap: () => Navigator.of(context).pop(Attachment.gallery),
        ),
        const Divider(),
        SwitchListTile(
          title: Text(l10n.chatFuller),
          subtitle: Text(l10n.chatFullerHelp),
          value: chat?.fuller ?? false,
          onChanged: chat == null || chat.busy
              ? null
              : ref.read(chatProvider.notifier).setFuller,
        ),
      ],
    );
  }
}
