// P1 kandang (D-2): numbers, dates and words the kandang screens share.
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';

final _upToOne = NumberFormat('#,##0.#', 'id');
final _one = NumberFormat('#,##0.0', 'id');

/// 4,6 or 90.
String decimalNumber(double value) => _upToOne.format(value);

/// A percentage with one decimal, without the sign.
String percentNumber(double value) => _one.format(value);

/// 18 Mar 2026.
String shortDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatShortDate(date);

String cageTypeLabel(AppLocalizations l10n, CageType type) => switch (type) {
  CageType.litter => l10n.cageTypeLitter,
  CageType.raised => l10n.cageTypeRaised,
  CageType.range => l10n.cageTypeRange,
};

/// The name of a kandang, also of a deleted one still in the history.
String cageName(Map<String, Cage> cages, String? id) => cages[id]?.name ?? '-';
