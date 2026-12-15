// P1 kandang (D-2): one kandang of the placement screen and its number.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'cage_view.dart';
import 'labels.dart';

/// Dispose with the screen that holds it.
class PlaceRow {
  PlaceRow.existing(CageView this.view)
    : fields = null,
      controller = TextEditingController();

  PlaceRow.added(CageFields this.fields, int birds)
    : view = null,
      controller = TextEditingController(text: birds > 0 ? '$birds' : '');

  final CageView? view;
  final CageFields? fields; // of a kandang not saved yet
  final TextEditingController controller;

  bool get blocked => view?.cohort != null;
  String get name => view?.cage.name ?? fields!.name.trim();
  int? get capacity => view == null ? fields!.capacity : view!.cage.capacity;
  int get birds => blocked ? 0 : parseCount(controller.text) ?? 0;
  int get over => overCapacity(capacity: capacity, present: 0, incoming: birds);

  CageShare get share => (cageId: view?.cage.id, create: fields, birds: birds);

  void dispose() => controller.dispose();
}

class PlaceRowField extends StatelessWidget {
  const PlaceRowField(
    this.row, {
    super.key,
    this.freeFrom,
    required this.onChanged,
  });

  final PlaceRow row;

  /// Set if another batch was still there on the day of this placement.
  final DateTime? freeFrom;
  final VoidCallback onChanged;

  String _about(AppLocalizations l10n) {
    final capacity = row.capacity;
    final view = row.view;
    if (view?.cohort case final cohort?) {
      final flock = cohort.summary.cohort.name;
      return capacity == null
          ? l10n.flockAndCount(flock, view!.birds)
          : l10n.cageOccupiedOf(flock, view!.birds, capacity);
    }
    if (capacity == null) return l10n.stateEmpty;
    return view == null
        ? l10n.cageHoldsUpTo(capacity)
        : l10n.cageEmptyCapacity(capacity);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: row.controller,
        enabled: !row.blocked,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          labelText: row.name,
          suffixText: l10n.birdsUnit,
          helperText: row.blocked
              ? '${_about(l10n)}\n${l10n.placeBlocked}'
              : _about(l10n),
          helperMaxLines: 3,
          errorText: row.over > 0
              ? l10n.placeTooMany(row.capacity!)
              : switch (freeFrom) {
                  null => null,
                  final day => l10n.cageFreeFrom(shortDate(context, day)),
                },
          errorMaxLines: 3,
        ),
      ),
    );
  }
}
