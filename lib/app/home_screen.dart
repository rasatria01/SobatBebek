import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Placeholder home; the real dashboard arrives in T1-12.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.homePlaceholder, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
