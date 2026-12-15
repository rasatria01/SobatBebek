// O-02 (D-4): "Lampirkan": a kandang or a photo for the question, and the
// switch for a fuller answer.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'chat_controller.dart';
import 'sheet_header.dart';

enum Attachment { kandang, photo }

/// Null if the sheet was closed.
Future<Attachment?> showAttachSheet(BuildContext context) =>
    showChatSheet<Attachment>(context, (context) => const _AttachSheet());

class _AttachSheet extends ConsumerWidget {
  const _AttachSheet();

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
          leading: const Icon(Icons.image_outlined),
          title: Text(l10n.chatAttachPhoto),
          onTap: () => Navigator.of(context).pop(Attachment.photo),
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
