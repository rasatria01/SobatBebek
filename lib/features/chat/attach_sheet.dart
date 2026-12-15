// O-02 (D-4, M3): "Lampirkan": a kandang or photos (camera or gallery) for the
// question, and the switch for a fuller answer. Photos are off while the kandang
// attached has a danger sign (R4).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'chat_controller.dart';
import 'sheet_header.dart';

enum Attachment { kandang, camera, gallery }

/// Why no photo can be added now: the kandang attached has a danger sign, its
/// records are being read, or photos are being checked.
enum PhotoBlock { held, loading, checking }

/// Null if the sheet was closed.
Future<Attachment?> showAttachSheet(
  BuildContext context, {
  required PhotoBlock? photoBlock,
}) => showChatSheet<Attachment>(
  context,
  (context) => _AttachSheet(photoBlock: photoBlock),
);

class _AttachSheet extends ConsumerWidget {
  const _AttachSheet({required this.photoBlock});

  final PhotoBlock? photoBlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider).value;
    final blocked = photoBlock != null;
    final why = switch (photoBlock) {
      PhotoBlock.held => l10n.chatPhotoHeld,
      PhotoBlock.loading => l10n.chatPhotoLoading,
      PhotoBlock.checking => l10n.chatPhotoBusy,
      null => null,
    };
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
          subtitle: Text(why ?? l10n.chatAttachPhotoHelp),
          enabled: !blocked,
          onTap: () => Navigator.of(context).pop(Attachment.camera),
        ),
        ListTile(
          leading: const Icon(Icons.image_outlined),
          title: Text(l10n.chatAttachPhoto),
          subtitle: why == null ? null : Text(why),
          enabled: !blocked,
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
