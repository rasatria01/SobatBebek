// P1 daily records (D-3): one batch on one day, with what was stored.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets/list_row.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import 'widgets.dart';

class DailyRow extends StatelessWidget {
  const DailyRow(
    this.batch, {
    super.key,
    required this.cages,
    required this.record,
    required this.date,
    required this.today,
    required this.vet,
  });

  final Cohort batch;

  /// The kandang names it lives in, joined; empty when in none.
  final String cages;

  /// Null when the day holds nothing.
  final DailyRecord? record;
  final DateTime date;
  final DateTime today;
  final bool vet;

  /// Only what was entered: a blank value is left out, never shown as 0.
  String _summary(AppLocalizations l10n, DailyRecord r) {
    final (whole, cracked) = (r.eggsWhole, r.eggsCracked);
    return [
      if (whole != null && cracked != null)
        l10n.dailyEggs(whole + cracked)
      else if (whole != null)
        l10n.dailyEggsWhole(whole)
      else if (cracked != null)
        l10n.dailyEggsCracked(cracked),
      if (r.feedKg case final kg?) l10n.dailyFeed(formatKg(kg)),
      if (r.deaths case final dead?) l10n.dailyDeaths(dead),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stored = record;
    final line = stored == null ? null : _summary(l10n, stored);
    final subtitle = [
      // The vet comes first, and colour alone does not say it.
      if (vet) l10n.caseStatusReferred,
      if (line != null)
        line.isEmpty ? l10n.dailyRecorded : line
      else if (vet)
        l10n.dailyVetMissing
      else
        date == today ? l10n.notRecordedToday : l10n.dailyMissing,
    ].join('\n');
    final normal = theme.extension<StatusColors>()!.normal;
    return ListRow(
      vet: vet,
      leading: vet ? Icons.medical_services : null,
      title: cages.isEmpty ? batch.name : l10n.cageAndFlock(cages, batch.name),
      subtitle: subtitle,
      badge: stored != null
          ? _Mark(
              icon: Icons.check_circle,
              text: l10n.dailyDone,
              ink: vet ? theme.colorScheme.onErrorContainer : normal,
            )
          : vet
          ? null
          : _Mark(
              text: l10n.dailyFill,
              ink: theme.colorScheme.onPrimary,
              fill: theme.colorScheme.primary,
            ),
      onTap: () => context.push(
        '/cohorts/${batch.id}/day',
        extra: date == today ? null : date,
      ),
    );
  }
}

/// "Sudah" or "Isi" at the end of a row.
class _Mark extends StatelessWidget {
  const _Mark({required this.text, required this.ink, this.fill, this.icon});

  final String text;
  final Color ink;
  final Color? fill;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: fill == null ? 0 : 16,
      vertical: 8,
    ),
    decoration: fill == null
        ? null
        : ShapeDecoration(color: fill, shape: const StadiumBorder()),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (icon != null) Icon(icon, size: 18, color: ink),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: ink),
        ),
      ],
    ),
  );
}
