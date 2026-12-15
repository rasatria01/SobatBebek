// P1 daily records (D-02, D-3): which batches are written down for a day.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/vet_card.dart';
import '../../app/widgets/ask_button.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../data/cage_store.dart';
import '../../l10n/app_localizations.dart';
import '../cage/cage_view.dart';
import '../cage/providers.dart';
import '../cage/when_cages.dart';
import 'daily_providers.dart';
import 'daily_row.dart';
import 'demo_banner.dart';
import 'day_switcher.dart';
import 'providers.dart';
import 'widgets.dart';

class DailyListScreen extends ConsumerStatefulWidget {
  const DailyListScreen({super.key});

  @override
  ConsumerState<DailyListScreen> createState() => _DailyListScreenState();
}

class _DailyListScreenState extends ConsumerState<DailyListScreen> {
  /// Null is today, which moves on with the clock.
  DateTime? _picked;

  /// The day on screen, kept while the next one is read.
  ({DateTime date, DayRecords records})? _shown;

  @override
  Widget build(BuildContext context) => whenCages(context, ref, (data, flags) {
    final date = _picked ?? data.today;
    final read = ref.watch(recordsOnProvider(date));
    if (read.value case final records?) {
      _shown = (date: date, records: records);
    }
    final shown = _shown;
    if (shown == null || read.hasError) {
      return whenReady(context, read, (_) => const SizedBox.shrink());
    }
    return _build(context, data, flags, shown.date, shown.records);
  });

  Widget _build(
    BuildContext context,
    CageData data,
    VetFlags flags,
    DateTime date,
    DayRecords records,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final open = [
      for (final c in data.cohorts.values)
        if (c.summary.cohort.closedAt == null) c.summary.cohort,
    ];
    final views = cageViews(data, flags);
    String cagesOf(String cohortId) => cageNamesOf(views, cohortId).join(' + ');
    // Vet first, then by the kandang name.
    final listed = open.where((c) => !c.arrivalDate.isAfter(date)).toList()
      ..sort((a, b) {
        final vet = (flags.covers(b.id) ? 1 : 0) - (flags.covers(a.id) ? 1 : 0);
        return vet != 0 ? vet : cagesOf(a.id).compareTo(cagesOf(b.id));
      });
    final done = listed.where((c) => records.containsKey(c.id)).length;
    final empty = [
      for (final v in views)
        if (v.stay == null) v.cage.name,
    ]..sort();
    final first = open
        .map((c) => c.arrivalDate)
        .fold(data.today, (a, b) => b.isBefore(a) ? b : a);
    return Scaffold(
      appBar: ScreenHeader(l10n.dailyTitle),
      body: ScreenBody(
        children: [
          if (ref.watch(demoDataProvider).value ?? false) const DemoBanner(),
          if (flags.unreadable) VetCard([l10n.casesNotOpened]),
          DaySwitcher(
            date: date,
            today: data.today,
            first: first,
            onChanged: (d) =>
                setState(() => _picked = d == data.today ? null : d),
          ),
          if (listed.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.dailyNone, textAlign: TextAlign.center),
            )
          else
            SectionCard(
              title: l10n.dailyProgress(done, listed.length),
              children: [
                LinearProgressIndicator(
                  value: done / listed.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          for (final c in listed)
            DailyRow(
              c,
              cages: cagesOf(c.id),
              record: records[c.id],
              date: date,
              today: data.today,
              vet: flags.covers(c.id),
            ),
          if (empty.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                l10n.dailyEmptyCages(empty.join(', ')),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: const AskButton(),
    );
  }
}
