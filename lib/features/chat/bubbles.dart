// O-02 (D-4): the farmer's message and the sender line of the app's replies.
import 'package:material_ui/material_ui.dart';

import '../../app/logo_mark.dart';
import '../../l10n/app_localizations.dart';
import 'chat_service.dart';

class FarmerBubble extends StatelessWidget {
  const FarmerBubble(this.entry, {super.key});

  final FarmerEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = entry.text ?? l10n.chatHidden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (entry.chip case final name?)
          Chip(
            avatar: const Icon(Icons.home_outlined),
            label: Text(l10n.chatChip(name)),
          ),
        if (entry.photo)
          Chip(
            avatar: const Icon(Icons.image_outlined),
            label: Text(l10n.chatPhotoCount(entry.photos)),
          ),
        if (text.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(left: 48),
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(text),
            ),
          ),
      ],
    );
  }
}

/// A reply of the app, under its name and mark.
class FromSobatBebek extends StatelessWidget {
  const FromSobatBebek({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const LogoMark(),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              AppLocalizations.of(context).chatSender,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}
