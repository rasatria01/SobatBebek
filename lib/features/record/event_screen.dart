// P1 events (D-03): log one event of a cohort.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/record_store.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../cage/added_birds_note.dart';
import '../cage/providers.dart';
import 'providers.dart';
import 'widgets.dart';

String eventLabel(AppLocalizations l10n, EventType type) => switch (type) {
  EventType.feedChangeSudden => l10n.eventFeedSudden,
  EventType.feedChangeGradual => l10n.eventFeedGradual,
  EventType.birdsAdded => l10n.eventBirdsAdded,
  EventType.moved => l10n.eventMoved,
  EventType.vaccination => l10n.eventVaccination,
  EventType.other => l10n.eventOther,
  EventType.kandangMove => l10n.eventKandangMove,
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
      (all) => _Form(
        cohortId,
        store,
        all,
        // R4, D-2: no new birds for a batch with an open vet case.
        sick: ref.watch(vetFlagsProvider).value?.covers(cohortId) ?? false,
      ),
    ),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.cohortId, this.store, this.all, {required this.sick});

  final String cohortId;
  final RecordStore store;
  final List<CohortSummary> all;
  final bool sick;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _count = TextEditingController();
  final _note = TextEditingController();
  EventType? _type;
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

  bool get _addsBirds => _type == EventType.birdsAdded;

  bool get _complete =>
      _type != null && (!_addsBirds || (parseCount(_count.text) ?? 0) > 0);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(recordControllerProvider);
    final type = _type!;
    final date = _date;
    final count = _addsBirds ? parseCount(_count.text) : null;
    final note = _note.text.trim();
    final confirmed = _warnings.isNotEmpty;
    // Busy until done: a second submit would count the birds twice.
    setState(() => _busy = true);
    var saved = false;
    await trySave(context, () async {
      if (count != null && !confirmed) {
        final check = await widget.store.checkBirds(
          type: type,
          cohortId: widget.cohortId,
          date: date,
          count: count,
        );
        if (check.alreadyIn > 0) {
          if (!mounted) return;
          FocusScope.of(context).unfocus();
          setState(
            () => _warnings = [
              l10n.warnAlreadyIn(check.alreadyIn),
              l10n.warnConfirm,
            ],
          );
          return;
        }
      }
      await controller.write(
        (store) => store.addEvent(
          cohortId: widget.cohortId,
          date: date,
          type: type,
          count: count,
          note: note.isEmpty ? null : note,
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
          onPicked: (d) => _edited(() => _date = d),
        ),
        RadioGroup<EventType>(
          groupValue: _type,
          onChanged: (t) => _edited(() => _type = t),
          child: Column(
            children: [
              for (final t in EventType.loggable)
                if (!widget.sick || t != EventType.birdsAdded)
                  RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: t,
                    title: Text(eventLabel(l10n, t)),
                  ),
            ],
          ),
        ),
        if (widget.sick) Text(l10n.addedBlockedVet),
        if (_addsBirds) ...[
          CountField(
            controller: _count,
            label: l10n.birdCount,
            onChanged: (_) => _edited(),
          ),
          AddedBirdsNote(widget.cohortId, added: parseCount(_count.text) ?? 0),
        ],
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
