// O-03 dashboard (P1): the flock figure, always next to the cohort age mix (G2),
// and the way to each cohort's charts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/indicators/flock.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'providers.dart';
import 'trend_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(flockProvider),
    (flock) => _build(context, flock),
  );

  Widget _build(BuildContext context, Flock flock) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (:hdp, :cohorts, :minObservedDays) = flock;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dashboardTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (cohorts.isEmpty)
            Text(l10n.dashboardNoCohorts)
          else ...[
            Text(l10n.flockHdpTitle, style: text.titleMedium),
            const SizedBox(height: 8),
            if (hdp.hdp case final value?) ...[
              Text(l10n.percent(decimal(value)), style: text.displaySmall),
              Text(l10n.flockCoverage(hdp.observedDays, flockWindowDays)),
              const SizedBox(height: 8),
              Text(l10n.flockAgeNote, style: text.bodySmall),
            ] else
              Text(l10n.flockNoData(minObservedDays, flockWindowDays)),
            const SizedBox(height: 24),
            Text(l10n.ageMixTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            for (final (:summary, :observedDays) in cohorts)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: ListTile(
                  title: Text(summary.cohort.name),
                  subtitle: Text(
                    [
                      if (summary.ageWk case final age?)
                        l10n.ageWeeks(age)
                      else
                        l10n.ageUnknown,
                      l10n.liveBirds(summary.live),
                      if (observedDays > 0)
                        l10n.flockCohortDays(observedDays, flockWindowDays)
                      else
                        l10n.flockNotCounted,
                    ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push('/cohorts/${summary.cohort.id}/dashboard'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
