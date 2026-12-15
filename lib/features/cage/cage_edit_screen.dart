// P1 kandang (D-2): change one kandang.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'cage_fields.dart';
import 'cage_view.dart';
import 'delete_cage.dart';
import 'when_cages.dart';

class CageEditScreen extends ConsumerWidget {
  const CageEditScreen(this.cageId, {super.key});

  final String cageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenCages(context, ref, (data, flags) {
        final view = cageViews(
          data,
          flags,
        ).where((v) => v.cage.id == cageId).firstOrNull;
        return view == null ? Scaffold(appBar: AppBar()) : _Form(view);
      });
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.view);

  final CageView view;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _draft = CageDraft(cage: widget.view.cage);
  bool _busy = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fields = _draft.fields!;
    final controller = ref.read(recordControllerProvider);
    setState(() => _busy = true);
    final saved = await trySave(
      context,
      () => controller.write(
        (store) => store.cages.update(widget.view.cage.id, fields),
      ),
    );
    if (!mounted) return;
    if (saved) {
      context.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = widget.view;
    final occupied = view.cohort != null;
    final fields = _draft.fields;
    final tooSmall =
        occupied && fields != null && fields.capacity! < view.birds;
    return FormScaffold(
      title: l10n.cageEditTitle(view.cage.name),
      buttonLabel: l10n.save,
      onPressed: _busy || fields == null || tooSmall ? null : _save,
      children: [
        CageFieldsForm(
          draft: _draft,
          withNote: true,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (occupied) Text(l10n.cageHoldsNow(view.birds)),
        TextButton.icon(
          onPressed: _busy ? null : () => deleteCage(context, ref, view),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.cageDelete),
        ),
      ],
    );
  }
}
