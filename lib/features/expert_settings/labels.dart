// K-03 expert settings (T2-09): the Indonesian wording of every editable
// number. No parameter key reaches the screen.
import 'package:intl/intl.dart';

import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/catalog.dart';
import '../../domain/reasoning/param_edit.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../case/case_text.dart';
import 'providers.dart';

/// How one number is shown: under [section], as its stored value times [scale],
/// as an amount of money if [rupiah].
typedef ValueField = ({
  String section,
  String label,
  double scale,
  bool rupiah,
});

String kindTitle(AppLocalizations l10n, ParamKind kind) => switch (kind) {
  ParamKind.bn => l10n.expertCauses,
  ParamKind.utility => l10n.expertActions,
  ParamKind.thresholds => l10n.expertLimits,
  _ => throw ArgumentError.value(kind, 'kind', 'not editable'),
};

/// The shipped version number, or the number of the edit.
String versionText(AppLocalizations l10n, bool edited, int version) => edited
    ? l10n.expertEdited(editNumber(version))
    : l10n.expertShipped(version);

String _action(AppLocalizations l10n, String code) =>
    switch (ActionId.values.firstWhere((a) => a.code == code)) {
      ActionId.a1 => l10n.expertActionFeed,
      ActionId.a2 => l10n.expertActionStress,
      ActionId.a3 => l10n.expertActionOldFeed,
      ActionId.a4 => throw ArgumentError.value(code, 'code', 'not editable'),
      ActionId.a5 => l10n.expertActionCull,
      ActionId.a6 => l10n.expertActionWatch,
    };

String _cause(AppLocalizations l10n, String code) =>
    causeText(l10n, Cause.values.firstWhere((c) => c.code == code));

String _sign(AppLocalizations l10n, String code) => evidenceText(
  l10n,
  EvidenceId.values.firstWhere((e) => e.code == code),
  true,
);

/// [ages] are needed for the age priors of the network.
ValueField valueField(
  AppLocalizations l10n,
  ParamKind kind,
  String path, {
  AgeLimits? ages,
}) {
  ValueField field(
    String section,
    String label, [
    double scale = 1,
    bool rupiah = false,
  ]) => (section: section, label: label, scale: scale, rupiah: rupiah);
  if (kind == ParamKind.thresholds) {
    final entry = l10n.expertEntrySection, alert = l10n.expertAlertSection;
    return switch (path) {
      'entry.feed_g_min' => field(entry, l10n.expertFeedMin),
      'entry.feed_g_max' => field(entry, l10n.expertFeedMax),
      turunPointsPath => field(alert, l10n.expertDropPoints),
      // Stored below zero, entered as the size of the drop.
      turunDropPath => field(alert, l10n.expertSuddenDrop, -1),
      _ => throw ArgumentError.value(path, 'path', 'no label'),
    };
  }
  return switch (path.split('.')) {
    ['network', 'priors', final c] => field(
      l10n.expertPriorSection,
      _cause(l10n, c),
      100,
    ),
    ['network', 'c5_prior_by_age', final age] => field(
      l10n.expertAgeSection,
      switch (age) {
        'young' => l10n.expertAgeYoung(ages!.mid),
        'mid' => l10n.expertAgeMid(ages!.mid, ages.old),
        'old' => l10n.expertAgeOld(ages!.old),
        _ => l10n.expertAgeUnknown,
      },
      100,
    ),
    ['network', 'links', final c, final e] => field(
      l10n.expertLinkSection(_cause(l10n, c)),
      _sign(l10n, e),
      100,
    ),
    ['network', 'leaks', final e] => field(
      l10n.expertLeakSection,
      _sign(l10n, e),
      100,
    ),
    ['delta_h', final a, final c] => field(
      l10n.expertGainSection,
      l10n.expertGain(_action(l10n, a), _cause(l10n, c)),
    ),
    ['cost_rp', final a] => field(
      l10n.expertCostSection,
      _action(l10n, a),
      1,
      true,
    ),
    ['extra_feed_g', final a] => field(
      l10n.expertExtraFeedSection,
      _action(l10n, a),
    ),
    _ => throw ArgumentError.value(path, 'path', 'no label'),
  };
}

final _number = NumberFormat('0.###', 'id');
final _grouped = NumberFormat('#,##0.###', 'id');

/// [value] as typed: a comma for decimals, no grouping.
String inputText(ValueField field, num value) =>
    _number.format(value * field.scale);

/// [value] as shown: a percent sign after a chance, money grouped.
String valueText(AppLocalizations l10n, ValueField field, num? value) {
  if (value == null) return '-';
  if (field.rupiah) return l10n.expertRupiah(_grouped.format(value));
  final text = inputText(field, value);
  return field.scale == 100 ? '$text%' : text;
}

final _typed = RegExp(r'^\d{1,9}(,\d{1,3})?$');

/// The stored value of a typed one, or null if it is not a plain number. A dot
/// is refused: it could be meant as a thousands separator.
num? typedValue(ValueField field, String text) {
  final trimmed = text.trim();
  if (!_typed.hasMatch(trimmed)) return null;
  final shown = double.parse(trimmed.replaceAll(',', '.'));
  // Without the rounding noise of the division.
  return double.parse((shown / field.scale).toStringAsFixed(10));
}
