// P1 record entry (D-01, D-02): first-run farm setup and the cohort list.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/record_store.dart';
import '../../l10n/app_localizations.dart';
import '../cage/cage_view.dart';
import '../cage/providers.dart';
import '../case/case_tile.dart';
import 'providers.dart';
import 'widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(farmProvider),
    (farm) => farm == null ? const _FarmSetup() : const _CohortList(),
  );
}

class _FarmSetup extends ConsumerStatefulWidget {
  const _FarmSetup();

  @override
  ConsumerState<_FarmSetup> createState() => _FarmSetupState();
}

class _FarmSetupState extends ConsumerState<_FarmSetup> {
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final controller = ref.read(recordControllerProvider);
    await trySave(context, () => controller.createFarm(_name.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormScaffold(
      title: l10n.appTitle,
      buttonLabel: l10n.farmStart,
      onPressed: _busy || _name.text.trim().isEmpty ? null : _save,
      children: [
        Text(l10n.farmIntro),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.farmName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        // A new phone starts from the backup of the old one (T1-13).
        TextButton(
          onPressed: _busy ? null : () => context.push('/backup'),
          child: Text(l10n.restoreTitle),
        ),
      ],
    );
  }
}

class _CohortList extends ConsumerStatefulWidget {
  const _CohortList();

  @override
  ConsumerState<_CohortList> createState() => _CohortListState();
}

class _CohortListState extends ConsumerState<_CohortList> {
  // The app may come back on another day: "recorded today" is read again.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(cohortsProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // starts listening
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return whenReady(context, ref.watch(cohortsProvider), (all) {
      final open = all.where((s) => s.cohort.closedAt == null);
      final closed = all.where((s) => s.cohort.closedAt != null);
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle),
          actions: [
            IconButton(
              tooltip: l10n.cagesTitle,
              icon: const Icon(Icons.home_work_outlined),
              onPressed: () => context.push('/kandang'),
            ),
            IconButton(
              tooltip: l10n.chatTitle,
              icon: const Icon(Icons.chat),
              onPressed: () => context.push('/chat'),
            ),
            IconButton(
              tooltip: l10n.dashboardTitle,
              icon: const Icon(Icons.show_chart),
              onPressed: () => context.push('/dashboard'),
            ),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings),
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            if (ref.watch(demoDataProvider).value ?? false)
              Card(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.science),
                  title: Text(l10n.demoBanner),
                ),
              ),
            if (open.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.cohortsEmpty, textAlign: TextAlign.center),
              ),
            for (final s in open) _OpenCohort(s),
            if (closed.isNotEmpty) ListTile(title: Text(l10n.cohortsClosed)),
            for (final s in closed) ...[
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(s.cohort.name),
                onTap: () => context.push('/cohorts/${s.cohort.id}'),
              ),
              CohortCases(s.cohort.id, show: ShownCases.vet),
            ],
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/new-cohort'),
          icon: const Icon(Icons.add),
          label: Text(l10n.cohortNew),
        ),
      );
    });
  }
}

class _OpenCohort extends ConsumerWidget {
  const _OpenCohort(this.summary);

  final CohortSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (:cohort, :live, :ageWk, :recordedToday) = summary;
    final cages = ref.watch(cageDataProvider).value;
    final names = [
      for (final p in cages?.placements ?? const <Placement>[])
        if (p.cohortId == cohort.id) cages!.everyCage[p.cageId]!.name,
    ];
    final unplaced =
        cages != null &&
        unplacedCohorts(cages).any((c) => c.summary.cohort.id == cohort.id);
    final entry = ListTile(
      leading: Icon(
        recordedToday ? Icons.check_circle : Icons.radio_button_unchecked,
      ),
      title: Text(cohort.name),
      subtitle: Text(
        [
          if (names.isNotEmpty) names.join(', '),
          l10n.liveBirds(live),
          if (ageWk != null) l10n.ageWeeks(ageWk),
          recordedToday ? l10n.recordedToday : l10n.notRecordedToday,
        ].join('\n'),
      ),
      trailing: IconButton(
        tooltip: l10n.cohortDetails,
        icon: const Icon(Icons.more_horiz),
        onPressed: () => context.push('/cohorts/${cohort.id}'),
      ),
      onTap: () => context.push('/cohorts/${cohort.id}/day'),
    );
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          entry,
          if (unplaced)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.unplacedShort),
                  TextButton(
                    onPressed: () =>
                        context.push('/cohorts/${cohort.id}/place'),
                    child: Text(l10n.placeAction),
                  ),
                ],
              ),
            ),
          CohortCases(cohort.id, show: ShownCases.leading),
        ],
      ),
    );
  }
}
