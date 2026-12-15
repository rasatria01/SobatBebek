// P1 kandang (D-2): the fields of a kandang, for adding and changing one.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../data/database.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'labels.dart';

/// What is being typed. Dispose with the widget that holds it.
class CageDraft {
  CageDraft({Cage? cage, String name = ''})
    : name = TextEditingController(text: cage?.name ?? name),
      capacity = TextEditingController(text: '${cage?.capacity ?? ''}'),
      area = TextEditingController(
        text: switch (cage?.areaM2) {
          null => '',
          final a => '$a'.replaceAll(RegExp(r'\.0$'), '').replaceAll('.', ','),
        },
      ),
      note = TextEditingController(text: cage?.note ?? ''),
      type = cage?.type;

  final TextEditingController name, capacity, area, note;

  /// Null until the farmer picks one.
  CageType? type;

  /// A name and a capacity are needed; an area may be left out, not guessed at.
  CageFields? get fields {
    final birds = parseCount(capacity.text);
    final m2 = double.tryParse(area.text.trim().replaceAll(',', '.'));
    if (name.text.trim().isEmpty || birds == null || birds <= 0) return null;
    if (area.text.trim().isNotEmpty && (m2 == null || m2 <= 0)) return null;
    return (
      name: name.text,
      capacity: birds,
      areaM2: m2,
      type: type,
      note: note.text,
    );
  }

  void dispose() {
    name.dispose();
    capacity.dispose();
    area.dispose();
    note.dispose();
  }
}

class CageFieldsForm extends StatefulWidget {
  const CageFieldsForm({
    super.key,
    required this.draft,
    required this.onChanged,
    this.withNote = false,
  });

  final CageDraft draft;
  final VoidCallback onChanged;
  final bool withNote;

  @override
  State<CageFieldsForm> createState() => _CageFieldsFormState();
}

class _CageFieldsFormState extends State<CageFieldsForm> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = widget.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: draft.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (_) => widget.onChanged(),
          decoration: InputDecoration(
            labelText: l10n.cageName,
            hintText: l10n.cageNameHint,
          ),
        ),
        const SizedBox(height: 12),
        CountField(
          controller: draft.capacity,
          label: l10n.cageCapacity,
          onChanged: (_) => widget.onChanged(),
        ),
        TextField(
          controller: draft.area,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            LengthLimitingTextInputFormatter(8),
          ],
          onChanged: (_) => widget.onChanged(),
          decoration: InputDecoration(
            labelText: l10n.cageArea,
            helperText: l10n.cageAreaHint,
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.cageType, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final type in CageType.values)
              ChoiceChip(
                label: Text(cageTypeLabel(l10n, type)),
                selected: draft.type == type,
                onSelected: (on) {
                  setState(() => draft.type = on ? type : null);
                  widget.onChanged();
                },
              ),
          ],
        ),
        if (widget.withNote) ...[
          const SizedBox(height: 12),
          TextField(
            controller: draft.note,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
            onChanged: (_) => widget.onChanged(),
            decoration: InputDecoration(
              labelText: l10n.cageNoteField,
              hintText: l10n.cageNoteHint,
            ),
          ),
        ],
      ],
    );
  }
}
