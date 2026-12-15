// P1 kandang (D-2): the birds of one batch shared out over kandang. Every bird
// gets a place before anything is saved.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/notifications.dart';
import '../../core/logger.dart';
import '../../data/cage_store.dart';
import '../../data/record_store.dart';
import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import '../referral/referral_screen.dart' show VetCard;
import 'cage_sheet.dart';
import 'cage_view.dart';
import 'place_progress.dart';
import 'place_row.dart';
import 'providers.dart';

class PlaceForm extends ConsumerStatefulWidget {
  const PlaceForm({
    super.key,
    required this.title,
    required this.step,
    required this.flock,
    required this.total,
    required this.arriving,
    required this.date,
    this.cohortId,
    required this.sick,
    required this.data,
    required this.flags,
    required this.save,
    required this.done,
  });

  final String title, step, flock;
  final int total;
  final bool arriving;

  /// The day the birds go in, and the batch if it is stored already.
  final DateTime date;
  final String? cohortId;

  /// The batch being placed has an open vet case.
  final bool sick;
  final CageData data;
  final VetFlags flags;
  final Future<void> Function(RecordStore, List<CageShare>) save;
  final void Function(GoRouter router) done;

  @override
  ConsumerState<PlaceForm> createState() => _PlaceFormState();
}

class _PlaceFormState extends ConsumerState<PlaceForm> {
  final _rows = <PlaceRow>[];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final views = cageViews(widget.data, widget.flags);
    _rows.addAll([
      for (final v in views)
        if (v.cohort == null) PlaceRow.existing(v),
      // Another batch: shown, but cannot be picked. A sick one is not offered.
      for (final v in views)
        if (v.cohort != null && !v.sick) PlaceRow.existing(v),
    ]);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  int get _placed => _rows.fold(0, (sum, r) => sum + r.birds);

  /// The day [row]'s kandang was left, if after the day of this placement.
  DateTime? _busyUntil(PlaceRow row) {
    final cageId = row.view?.cage.id;
    if (cageId == null || row.birds == 0) return null;
    final free = widget.data.freeFrom(cageId, widget.cohortId ?? '');
    return free != null && widget.date.isBefore(free) ? free : null;
  }

  /// A kandang made here is saved only with the placement.
  Future<void> _newCage() async {
    final l10n = AppLocalizations.of(context);
    final left = widget.total - _placed;
    final fields = await askNewCage(
      context,
      name: l10n.placeDefaultName(_rows.length + 1),
      note: left > 0 ? l10n.placeFillNote(left) : null,
    );
    if (fields == null || !mounted) return;
    final capacity = fields.capacity ?? left;
    final fill = left.clamp(0, capacity);
    setState(() => _rows.add(PlaceRow.added(fields, fill)));
  }

  Future<void> _save() async {
    final controller = ref.read(recordControllerProvider);
    final router = GoRouter.of(context);
    // Kept now: once saved the batch is placed, and this form may be gone.
    final PlaceForm(:arriving, :done) = widget;
    final notifier = arriving ? ref.read(alertNotifierProvider) : null;
    final shares = [
      for (final r in _rows)
        if (r.birds > 0) r.share,
    ];
    setState(() => _busy = true);
    final saved = await trySave(
      context,
      () => controller.write((store) => widget.save(store, shares)),
    );
    if (!saved) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    // D-07: the background job cannot ask, so ask once there is a cohort.
    if (notifier != null) unawaited(_askToNotify(notifier));
    done(router);
  }

  Future<void> _askToNotify(AlertNotifier notifier) async {
    try {
      await notifier.requestPermission();
    } catch (error, stack) {
      Logger().error('notification permission not asked', error, stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final complete =
        splitProblem(widget.total, [for (final r in _rows) r.birds]) == null &&
        _rows.every((r) => r.over == 0 && _busyUntil(r) == null);
    return FormScaffold(
      title: widget.title,
      buttonLabel: l10n.save,
      onPressed: _busy || !complete ? null : _save,
      children: [
        Text(widget.step),
        const SizedBox(height: 8),
        PlaceProgress(
          flock: widget.flock,
          total: widget.total,
          placed: _placed,
          arriving: widget.arriving,
        ),
        if (widget.sick) VetCard([l10n.vetContact]),
        const SizedBox(height: 8),
        for (final row in _rows)
          PlaceRowField(
            row,
            freeFrom: _busyUntil(row),
            onChanged: () => setState(() {}),
          ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _newCage,
          icon: const Icon(Icons.add),
          label: Text(l10n.placeNewCage),
        ),
        for (final v in cageViews(widget.data, widget.flags))
          if (v.sick)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.placeHidden(v.cage.name, v.cohort!.summary.cohort.name),
              ),
            ),
      ],
    );
  }
}
