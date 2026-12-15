// R4 P1 daily entry (D-6): shown under the death count once it reaches the
// sudden-deaths limit of the referral gate, before anything is saved.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reasoning/red_flags.dart';
import '../../l10n/app_localizations.dart';
import '../chat/vet_reply.dart' show openSigns;

class DeathsAlarm extends StatelessWidget {
  const DeathsAlarm({super.key, required this.deaths, required this.date});

  final int deaths;

  /// The day of the count; null is today.
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final onCard = colors.onErrorContainer;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        color: colors.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Icon(Icons.medical_services, size: 28, color: colors.error),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          switch (date) {
                            null => l10n.deathsAlarmToday(deaths),
                            final d => l10n.deathsAlarmOn(
                              deaths,
                              MaterialLocalizations.of(context)
                                  .formatShortDate(d),
                            ),
                          },
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: onCard,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.deathsAlarmBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: onCard,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: onCard,
                  side: BorderSide(color: onCard),
                ),
                onPressed: () => openSigns(
                  GoRouter.of(context),
                  Navigator.of(context),
                  flags: const {RedFlag.suddenDeath},
                ),
                child: Text(l10n.deathsAlarmSigns),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
