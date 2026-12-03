// O-03 cohort dashboard (P1, M1): % bertelur over 7 days against the estimated
// curve and the farm's calibrated baseline, with events and mortality.
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../record/event_screen.dart';
import '../record/widgets.dart';
import 'providers.dart';
import 'trend_chart.dart';

class CohortDashboardScreen extends ConsumerWidget {
  const CohortDashboardScreen(this.cohortId, {super.key});

  final String cohortId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(cohortChartProvider(cohortId)),
    (chart) => _build(context, chart),
  );

  Widget _build(BuildContext context, CohortChart chart) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final dates = MaterialLocalizations.of(context);
    final (
      :summary,
      :days,
      :events,
      :noTarget,
      :partlyOffCurve,
      :minObservedDays,
    ) = chart;
    final from = days.first.date, to = days.last.date;

    final actual = [for (final d in days) d.hdp7];
    final baseline = [for (final d in days) d.baseline];
    final hasBaseline = baseline.any((v) => v != null);
    final hdpLines = <TrendLine>[
      if (noTarget == null)
        (
          label: l10n.legendTarget,
          values: [for (final d in days) d.target],
          color: colors.outline,
          dash: const [6, 4],
        ),
      if (hasBaseline)
        (
          label: l10n.legendBaseline,
          values: baseline,
          color: colors.tertiary,
          dash: const [2, 3],
        ),
      (
        label: l10n.legendActual,
        values: actual,
        color: colors.primary,
        dash: null,
      ),
    ];
    final highest = hdpLines.expand((l) => l.values).nonNulls.fold(100.0, max);

    final mort = [for (final d in days) d.mort7];
    final worst = mort.nonNulls.fold(0.0, max);

    // One marker per date, however many events it holds.
    final eventDates = {for (final e in events) e.date}.toList();
    final markers = [for (final d in eventDates) d.difference(from).inDays];

    String? latest(
      List<double?> values, [
      String Function(double) format = decimal,
    ]) {
      final i = values.lastIndexWhere((v) => v != null);
      return i < 0
          ? null
          : l10n.latestValue(
              dates.formatShortMonthDay(days[i].date),
              format(values[i]!),
            );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chartTitle(summary.cohort.name))),
      // Not lazy: two charts and a short list.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary.ageWk case final age?)
              Text(l10n.ageWeeks(age))
            else
              Text(l10n.ageUnknown),
            Text(l10n.liveBirds(summary.live)),
            const SizedBox(height: 16),
            Text(l10n.hdpChartTitle, style: text.titleMedium),
            if (latest(actual) case final value?) ...[
              Text(value),
              const SizedBox(height: 8),
              TrendChart(
                lines: hdpLines,
                maxY: (highest / 20).ceil() * 20,
                from: from,
                to: to,
                markers: markers,
                height: 220,
              ),
              const SizedBox(height: 8),
              Legend(hdpLines.reversed.toList()),
              const SizedBox(height: 8),
              for (final note in [
                l10n.gapNote,
                switch (noTarget) {
                  null => l10n.targetProvisional,
                  NoTarget.noCurve => l10n.noCurve,
                  NoTarget.noAge => l10n.noAge,
                  NoTarget.offCurve => l10n.offCurve,
                },
                if (partlyOffCurve) l10n.partlyOffCurve,
                // Without a target there is no baseline either; said above.
                if (noTarget == null && !hasBaseline) l10n.noBaseline,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(note, style: text.bodySmall),
                ),
            ] else ...[
              const SizedBox(height: 8),
              Text(l10n.hdpEmpty(minObservedDays)),
            ],
            if (events.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.chartEvents, style: text.titleMedium),
              for (final e in events)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.chartEvent(
                      eventDates.indexOf(e.date) + 1,
                      dates.formatShortMonthDay(e.date),
                      eventLabel(l10n, e.type),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            Text(l10n.mortChartTitle, style: text.titleMedium),
            if (latest(mort, mortalityPercent) case final value?) ...[
              Text(value),
              const SizedBox(height: 8),
              TrendChart(
                lines: [
                  (
                    label: l10n.mortChartTitle,
                    values: mort,
                    color: colors.error,
                    dash: null,
                  ),
                ],
                maxY: max(1, (worst / 4).ceil() * 4),
                from: from,
                to: to,
                markers: markers,
                height: 140,
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(l10n.mortEmpty(minObservedDays)),
            ],
          ],
        ),
      ),
    );
  }
}
