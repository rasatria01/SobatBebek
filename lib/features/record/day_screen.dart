// P1 daily entry (D-02, P-01): one cohort on one day.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../app/widgets/two_up.dart';
import '../../data/record_store.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../domain/indicators/indicators.dart';
import '../../l10n/app_localizations.dart';
import '../cage/added_birds_note.dart';
import '../cage/labels.dart' show percentNumber;
import '../cage/providers.dart';
import 'count_stepper.dart';
import 'deaths_alarm.dart';
import 'providers.dart';
import 'widgets.dart';

class DayScreen extends ConsumerStatefulWidget {
  const DayScreen(this.cohortId, {super.key, this.initialDate});

  final String cohortId;

  /// The day picked on the daily list; today when null.
  final DateTime? initialDate;

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  /// Today when the screen opens, then only what the farmer picks: midnight
  /// must not swap the form under typed values.
  late DateTime? _date = widget.initialDate;

  @override
  Widget build(BuildContext context) =>
      whenReady(context, ref.watch(recordStoreProvider), (store) {
        final date = _date ??= store.today;
        return whenReady(
          context,
          ref.watch(dayProvider((cohortId: widget.cohortId, date: date))),
          (form) => _DayForm(
            // A new date starts a new form.
            key: ValueKey(form.day.date),
            form: form,
            onDate: (date) => setState(() => _date = date),
          ),
        );
      });
}

/// Null for empty; NaN for text that is not a number.
double? _parseKg(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t) ?? double.nan;
}

class _DayForm extends ConsumerStatefulWidget {
  const _DayForm({super.key, required this.form, required this.onDate});

  final DayForm form;
  final ValueChanged<DateTime> onDate;

  @override
  ConsumerState<_DayForm> createState() => _DayFormState();
}

class _DayFormState extends ConsumerState<_DayForm> {
  late final _record = widget.form.day.record;
  // Yesterday's feed is offered only while the form has never been saved.
  late final _prefill = takesDefaults(_record)
      ? widget.form.day.feedYesterday
      : null;
  late final _whole = _count(_record?.eggsWhole);
  late final _cracked = _count(_record?.eggsCracked);
  late final _feed = TextEditingController(
    text: switch (_record?.feedKg ?? _prefill) {
      final kg? => formatKg(kg),
      null => '',
    },
  );
  late final _deaths = _count(_record?.deaths);
  late final _culls = _count(_record?.culls);
  late final _added = _count(_record?.added);
  late final _note = TextEditingController(text: _record?.note ?? '');
  late bool _prefilled = _prefill != null;

  late final List<String> _initial;
  late final bool _openedToday;

  /// Warnings shown after a first tap on save; any edit clears them.
  List<String> _shown = const [];
  bool _empty = false;
  bool _feedInvalid = false;
  bool _busy = false;

  static TextEditingController _count(int? value) =>
      TextEditingController(text: value?.toString() ?? '');

  List<TextEditingController> get _fields => [
    _whole,
    _cracked,
    _feed,
    _deaths,
    _culls,
    _added,
    _note,
  ];

  List<String> get _texts => [for (final c in _fields) c.text];

  /// Something differs from what the form opened with.
  bool get _dirty => !listEquals(_texts, _initial);

  @override
  void initState() {
    super.initState();
    _initial = _texts;
    _openedToday = widget.form.day.date == widget.form.store.today;
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _edited([String? _]) => setState(() {
    _shown = const [];
    _empty = false;
    _feedInvalid = false;
  });

  DayValues get _values {
    final note = _note.text.trim();
    return (
      eggsWhole: parseCount(_whole.text),
      eggsCracked: parseCount(_cracked.text),
      feedKg: _parseKg(_feed.text),
      deaths: parseCount(_deaths.text),
      culls: parseCount(_culls.text),
      added: parseCount(_added.text),
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _save() async {
    final v = _values;
    if (v.feedKg?.isNaN ?? false) {
      setState(() => _feedInvalid = true);
      return;
    }
    // An untouched default is not an observation. Clearing a stored day is
    // allowed: it marks the values unobserved.
    const DayValues nothing = (
      eggsWhole: null,
      eggsCracked: null,
      feedKg: null,
      deaths: null,
      culls: null,
      added: null,
      note: null,
    );
    if ((_prefilled && !_dirty) || (_record == null && v == nothing)) {
      setState(() => _empty = true);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final controller = ref.read(recordControllerProvider);
    final day = widget.form.day;
    final store = widget.form.store;
    setState(() => _busy = true);
    var saved = false;
    await trySave(context, () async {
      final warnings = checkDay(
        liveStart: day.liveStart,
        params: widget.form.params,
        eggsWhole: v.eggsWhole,
        eggsCracked: v.eggsCracked,
        feedKg: v.feedKg,
        deaths: v.deaths,
        culls: v.culls,
        added: v.added,
      );
      // A change to an earlier day can leave a later one short of birds.
      if (!warnings.contains(EntryWarning.deathsOverLive) &&
          !warnings.contains(EntryWarning.cullsOverLive) &&
          await store.dayOverdraws(day.cohort.id, day.date, v)) {
        warnings.add(EntryWarning.cullsOverLive);
      }
      final messages = [
        for (final w in warnings)
          entryWarningText(
            l10n,
            w,
            liveStart: day.liveStart,
            params: widget.form.params,
            feedKg: v.feedKg,
          ),
        if (_openedToday && store.today != day.date)
          l10n.warnDayChanged(dates.formatFullDate(day.date)),
      ];
      if (messages.isNotEmpty) {
        messages.add(l10n.warnConfirm);
        // A second tap confirms exactly what is on screen.
        if (!listEquals(messages, _shown)) {
          if (!mounted) return;
          FocusScope.of(context).unfocus();
          setState(() => _shown = messages);
          return;
        }
      }
      await controller.write(
        (store) => store.saveDay(
          day.cohort.id,
          day.date,
          v,
          flags: warnings.map((w) => w.code),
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

  Future<void> _pickDate(DateTime date) async {
    if (date == widget.form.day.date) return;
    if (_dirty && !await confirmDiscard(context)) return;
    widget.onDate(date);
  }

  /// The laying % of the typed eggs; nothing until both counts are typed.
  List<Widget> _laying(AppLocalizations l10n, DayData day) {
    final percent = layingPercent(
      eggsWhole: parseCount(_whole.text),
      eggsCracked: parseCount(_cracked.text),
      live: day.liveStart,
    );
    if (percent == null) return const [];
    final value = percentNumber(percent);
    final text = day.date == widget.form.store.today
        ? l10n.layingToday(value)
        : l10n.layingOnDay(
            MaterialLocalizations.of(context).formatShortDate(day.date),
            value,
          );
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    ];
  }

  /// What the typed deaths and culls leave alive, and the alarm of the gate.
  List<Widget> _afterDeaths(AppLocalizations l10n, DayData day) {
    final deaths = parseCount(_deaths.text);
    final culls = parseCount(_culls.text);
    final left = birdsAfterDay(
      day.liveStart,
      deaths: deaths,
      culls: culls,
      added: parseCount(_added.text),
    );
    final moved = (deaths ?? 0) > 0 || (culls ?? 0) > 0;
    return [
      if (moved)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            l10n.birdsLeftAfter(left),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      if (deaths != null && widget.form.referral.isSuddenDeaths(deaths))
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DeathsAlarm(
            deaths: deaths,
            date: day.date == widget.form.store.today ? null : day.date,
          ),
        ),
    ];
  }

  /// An earlier save of this day was confirmed despite a warning.
  bool get _wasFlagged => _record != null && confirmedFlags(_record).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = widget.form.day;
    // R4, D-2: no birds into a batch with an open vet case. Closed until known.
    final flags = ref.watch(vetFlagsProvider).value;
    final sick = flags?.covers(day.cohort.id) ?? false;
    final form = FormScaffold(
      title: day.cohort.name,
      subtitle: l10n.dailyTitle,
      leading: const CloseButton(),
      buttonLabel: _shown.isEmpty ? l10n.save : l10n.saveAnyway,
      onPressed: _busy ? null : _save,
      warnings: [if (_empty) l10n.dayEmpty, ..._shown],
      children: [
        DateButton(
          label: l10n.date,
          date: day.date,
          first: day.cohort.arrivalDate,
          last: widget.form.store.lastDay(day.cohort),
          onPicked: _pickDate,
        ),
        SectionCard(
          children: [
            Text(
              l10n.liveAtStart(day.liveStart),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.emptyMeansUnknown,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        if (_wasFlagged) Text(l10n.dayFlagged),
        const SizedBox(height: 16),
        TwoUp(
          CountField(
            controller: _whole,
            label: l10n.eggsWhole,
            autofocus: true,
            onChanged: _edited,
          ),
          CountField(
            controller: _cracked,
            label: l10n.eggsCracked,
            onChanged: _edited,
          ),
        ),
        ..._laying(l10n, day),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _feed,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              LengthLimitingTextInputFormatter(8),
            ],
            onChanged: (_) {
              _prefilled = false;
              _edited();
            },
            decoration: InputDecoration(
              labelText: l10n.feedKg,
              helperText: _prefilled ? l10n.feedFromYesterday : null,
              errorText: _feedInvalid ? l10n.feedInvalid : null,
            ),
          ),
        ),
        CountStepper(
          controller: _deaths,
          label: l10n.deaths,
          onChanged: _edited,
        ),
        ..._afterDeaths(l10n, day),
        CountField(
          controller: _culls,
          label: l10n.culls,
          help: l10n.cullsHelp,
          onChanged: _edited,
        ),
        CountField(
          controller: _added,
          label: l10n.birdsAddedField,
          enabled: flags != null,
          blocked: sick ? l10n.addedBlockedVet : null,
          onChanged: _edited,
        ),
        AddedBirdsNote(
          day.cohort.id,
          added: (parseCount(_added.text) ?? 0) - (_record?.added ?? 0),
        ),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          onChanged: _edited,
          decoration: InputDecoration(labelText: l10n.note),
        ),
      ],
    );
    return PopScope(
      canPop: !_busy && !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _busy) return;
        if (await confirmDiscard(context) && context.mounted) context.pop();
      },
      child: form,
    );
  }
}
