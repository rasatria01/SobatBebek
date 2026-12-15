// D-3: the way to the chat from a main screen.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class AskButton extends StatelessWidget {
  const AskButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      tooltip: l10n.chatTitle,
      onPressed: () => context.push('/chat'),
      icon: const Icon(Icons.chat),
      label: Text(l10n.cageAskAny),
    );
  }
}
