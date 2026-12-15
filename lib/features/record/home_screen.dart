// P1 record entry (D-01, D-02): first-run farm setup, then the main screens.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'home_shell.dart';
import 'providers.dart';
import 'widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(farmProvider),
    (farm) => farm == null ? const _FarmSetup() : const HomeShell(),
  );
}

class _FarmSetup extends ConsumerStatefulWidget {
  const _FarmSetup();

  @override
  ConsumerState<_FarmSetup> createState() => _FarmSetupState();
}

class _FarmSetupState extends ConsumerState<_FarmSetup> {
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final controller = ref.read(recordControllerProvider);
    await trySave(context, () => controller.createFarm(_name.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormScaffold(
      title: l10n.appTitle,
      buttonLabel: l10n.farmStart,
      onPressed: _busy || _name.text.trim().isEmpty ? null : _save,
      children: [
        Text(l10n.farmIntro),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l10n.farmName),
        ),
        const SizedBox(height: 16),
        // A new phone starts from the backup of the old one (T1-13).
        TextButton(
          onPressed: _busy ? null : () => context.push('/backup'),
          child: Text(l10n.restoreTitle),
        ),
      ],
    );
  }
}
