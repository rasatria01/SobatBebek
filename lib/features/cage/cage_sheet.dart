// P1 kandang (D-2): the sheet for a new kandang.
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import 'cage_fields.dart';

/// Asks for a new kandang; null if the farmer backs out. Nothing is saved here.
/// [note] is shown above the buttons.
Future<CageFields?> askNewCage(
  BuildContext context, {
  String name = '',
  String? note,
}) => showModalBottomSheet<CageFields>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _NewCageSheet(name, note),
);

class _NewCageSheet extends StatefulWidget {
  const _NewCageSheet(this.name, this.note);

  final String name;
  final String? note;

  @override
  State<_NewCageSheet> createState() => _NewCageSheetState();
}

class _NewCageSheetState extends State<_NewCageSheet> {
  late final _draft = CageDraft(name: widget.name);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fields = _draft.fields;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.cageNew, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          CageFieldsForm(draft: _draft, onChanged: () => setState(() {})),
          if (widget.note case final note?) ...[
            const SizedBox(height: 12),
            Text(note),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: fields == null
                ? null
                : () => Navigator.pop(context, fields),
            child: Text(l10n.cageSave),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
        ],
      ),
    );
  }
}
