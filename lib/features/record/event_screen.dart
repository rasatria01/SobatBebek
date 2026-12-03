// P1 events (D-03): log one event of a cohort.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/record_store.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';
import 'widgets.dart';

String eventLabel(AppLocalizations l10n, EventType type) => switch (type) {
  EventType.feedChangeSudden => l10n.eventFeedSudden,
  EventType.feedChangeGradual => l10n.eventFeedGradual,
  EventType.birdsAdded => l10n.eventBirdsAdded,
  EventType.moved => l10n.eventMoved,
  EventType.vaccination => l10n.eventVaccination,
  EventType.other => l10n.eventOther,
};

class EventScreen extends ConsumerWidget {
  const EventScreen(this.cohortId, {super.key});

  final String cohortId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(recordStoreProvider),
    (store) => whenReady(
      context,
      ref.watch(cohortsProvider),
      (all) => _Form(cohortId, store, all),
    ),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.cohortId, this.store, this.all);

  final String cohortId;
  final RecordStore store;
  final List<CohortSummary> all;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _count = TextEditingController();
  final _note = TextEditingController();
  EventType? _type;
  String? _to;
  late DateTime _date = widget.store.today;

  /// Shown after a first tap on save; any edit clears them.
  List<String> _warnings = const [];
  bool _busy = false;

  late final _cohort = widget.all
      .firstWhere((s) => s.cohort.id == widget.cohortId)
      .cohort;

  @override
  void dispose() {
    _count.dispose();
    _note.dispose();
    super.dispose();
  }

  void _edited([VoidCallback? change]) => setState(() {
    change?.call();
    _warnings = const [];
  });

  bool get _movesBirds =>
      _type == EventType.birdsAdded || _type == EventType.moved;

  bool get _complete =>
      _type != null &&
      (!_movesBirds || (parseCount(_count.text) ?? 0) > 0) &&
      (_type != EventType.moved || _to != null);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(recordControllerProvider);
    final type = _type!;
    final date = _date;
    final count = _movesBirds ? parseCount(_count.text) : null;
    final to = type == EventType.moved ? _to : null;
    final note = _note.text.trim();
    final confirmed = _warnings.isNotEmpty;
    // Busy until done: a second submit would count the birds twice.
    setState(() => _busy = true);
    var saved = false;
    await trySave(context, () async {
      var overLive = false;
      if (count != null) {
        final check = await widget.store.checkBirds(
          type: type,
          cohortId: widget.cohortId,
          date: date,
          count: count,
          toCohortId: to,
        );
        overLive = check.overLive;
        final warnings = [
          if (check.overLive) l10n.warnMoveOverLive,
          if (check.alreadyOut > 0) l10n.warnAlreadyOut(check.alreadyOut),
          if (check.alreadyIn > 0)
            type == EventType.moved
                ? l10n.warnAlreadyInTarget(check.alreadyIn)
                : l10n.warnAlreadyIn(check.alreadyIn),
        ];
        if (warnings.isNotEmpty && !confirmed) {
          if (!mounted) return;
          FocusScope.of(context).unfocus();
          setState(() => _warnings = [...warnings, l10n.warnConfirm]);
          return;
        }
      }
      await controller.write(
        (store) => store.addEvent(
          cohortId: widget.cohortId,
          date: date,
          type: type,
          count: count,
          toCohortId: to,
          note: note.isEmpty ? null : note,
          flags: [if (overLive) EntryWarning.cullsOverLive.code],
        ),
      );
      saved = true;
    });
    if (!mounted) return;
    if (saved) {
      context.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A move needs another open cohort that existed on the chosen date.
    final targets = [
      for (final s in widget.all)
        if (s.cohort.closedAt == null &&
            s.cohort.id != widget.cohortId &&
            !_date.isBefore(s.cohort.arrivalDate))
          s.cohort,
    ];
    return FormScaffold(
      title: '${l10n.eventNew}: ${_cohort.name}',
      buttonLabel: _warnings.isEmpty ? l10n.save : l10n.saveAnyway,
      onPressed: _busy || !_complete ? null : _save,
      warnings: _warnings,
      children: [
        DateButton(
          label: l10n.date,
          date: _date,
          first: _cohort.arrivalDate,
          last: widget.store.lastDay(_cohort),
          onPicked: (d) => _edited(() {
            _date = d;
            _to = null;
          }),
        ),
        RadioGroup<EventType>(
          groupValue: _type,
          onChanged: (t) => _edited(() => _type = t),
          child: Column(
            children: [
              for (final t in EventType.values)
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  value: t,
                  title: Text(eventLabel(l10n, t)),
                ),
            ],
          ),
        ),
        if (_movesBirds)
          CountField(
            controller: _count,
            label: l10n.birdCount,
            onChanged: (_) => _edited(),
          ),
        if (_type == EventType.moved)
          if (targets.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.moveNoTarget),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                key: ValueKey(_date),
                initialValue: _to,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.moveTarget,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final c in targets)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => _edited(() => _to = v),
              ),
            ),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.note,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
