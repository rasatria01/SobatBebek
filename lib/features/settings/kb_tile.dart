// P4 (T3-05) settings: which version of the starter guides is installed.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../library/providers.dart';

class KbTile extends ConsumerWidget {
  const KbTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shown = switch (ref.watch(kbInfoProvider)) {
      AsyncData(value: null) => l10n.kbMissing,
      AsyncData(value: final info?) => l10n.kbInstalled(
        info.version,
        info.sources,
      ),
      AsyncError() => l10n.kbUnreadable,
      _ => null,
    };
    return ListTile(
      leading: const Icon(Icons.menu_book),
      title: Text(l10n.kbTitle),
      subtitle: shown == null ? null : Text(shown),
    );
  }
}
