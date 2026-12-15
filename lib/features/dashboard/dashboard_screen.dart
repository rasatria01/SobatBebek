// O-03 dashboard (P1): the flock figure, always next to the cohort age mix (G2),
// and the way to each cohort's charts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/section_title.dart';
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
      appBar: ScreenHeader(l10n.dashboardTitle),
      body: ScreenBody(
        children: [
          if (cohorts.isEmpty)
            Text(l10n.dashboardNoCohorts)
          else ...[
            SectionCard(
              title: l10n.flockHdpTitle,
              children: [
                if (hdp.hdp case final value?) ...[
                  Text(l10n.percent(decimal(value)), style: text.displaySmall),
                  Text(l10n.flockCoverage(hdp.observedDays, flockWindowDays)),
                  Text(l10n.flockAgeNote, style: text.bodySmall),
                ] else
                  Text(l10n.flockNoData(minObservedDays, flockWindowDays)),
              ],
            ),
            SectionTitle(l10n.ageMixTitle),
            for (final (:summary, :observedDays) in cohorts)
              ListRow(
                title: summary.cohort.name,
                subtitle: [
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
                onTap: () =>
                    context.push('/cohorts/${summary.cohort.id}/dashboard'),
              ),
          ],
        ],
      ),
    );
  }
}
