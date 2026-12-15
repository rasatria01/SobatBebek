// P1 kandang (D-2): move birds of a batch to another kandang. One with an open
// vet case may still be moved, with the warning shown.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import '../referral/referral_screen.dart' show VetCard;
import 'cage_view.dart';
import 'labels.dart';
import 'move_amount.dart';
import 'move_target.dart';
import 'providers.dart';
import 'when_cages.dart';

class MoveScreen extends ConsumerWidget {
  const MoveScreen(this.cageId, {super.key});

  final String cageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenCages(context, ref, (data, flags) => _Form(cageId, data, flags));
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.cageId, this.data, this.flags);

  final String cageId;
  final CageData data;
  final VetFlags flags;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  // As it was on opening: the move itself changes the data under the screen.
  // The store checks again when saving.
  late final _views = cageViews(widget.data, widget.flags);
  late final _source = _views
      .where((v) => v.cage.id == widget.cageId && v.cohort != null)
      .firstOrNull;
  final _count = TextEditingController();
  final _reason = TextEditingController();
  late DateTime _date = widget.data.today;
  bool _all = false;
  String? _to;
  bool _busy = false;

  @override
  void dispose() {
    _count.dispose();
    _reason.dispose();
    super.dispose();
  }

  int get _most =>
      movable(inCage: _source!.birds, live: _source.cohort!.summary.live);

  int get _moving => _all ? _most : parseCount(_count.text) ?? 0;

  Future<void> _save() async {
    final controller = ref.read(recordControllerProvider);
    final cohortId = _source!.stay!.cohortId;
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    final saved = await trySave(
      context,
      () => controller.write(
        (store) => store.cages.move(
          fromCageId: widget.cageId,
          toCageId: _to!,
          birds: _all ? null : _moving,
          date: _date,
          reason: _reason.text,
          sick: widget.flags.of(cohortId),
        ),
      ),
    );
    // The save changes what is under this screen: leave even if it is gone.
    if (saved) {
      router.pop();
    } else if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final source = _source;
    if (source == null) return Scaffold(appBar: AppBar());
    final flock = source.cohort!.summary.cohort.name;
    final targets = [
      for (final v in _views)
        if (v.cage.id != widget.cageId)
          MoveTarget.of(source, v, moving: _moving),
    ]..sort((a, b) => (a.block == null ? 0 : 1) - (b.block == null ? 0 : 1));
    final chosen = targets.where((t) => t.view.cage.id == _to).firstOrNull;
    final complete =
        _moving > 0 &&
        _moving <= _most &&
        chosen != null &&
        chosen.block == null &&
        chosen.over == 0;
    final free = _to == null
        ? null
        : widget.data.freeFrom(_to!, source.stay!.cohortId);
    final tooEarly = free != null && _date.isBefore(free);
    return FormScaffold(
      title: l10n.moveTitle,
      buttonLabel: l10n.moveSave,
      onPressed: _busy || !complete || tooEarly ? null : _save,
      children: [
        Text(l10n.moveFrom),
        Text(
          l10n.cageAndFlock(source.cage.name, flock),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(
          source.cagesOfCohort > 1
              ? l10n.cagePlacedBirds(source.birds)
              : l10n.liveBirds(source.birds),
        ),
        if (source.sick)
          VetCard([l10n.moveVetWarning(source.cage.name), l10n.vetContact]),
        const SizedBox(height: 16),
        MoveAmount(
          all: _all,
          most: _most,
          cage: source.cage.name,
          controller: _count,
          onAll: (all) => setState(() => _all = all),
          onChanged: () => setState(() {}),
        ),
        Text(l10n.moveTo, style: Theme.of(context).textTheme.titleMedium),
        if (targets.isEmpty) Text(l10n.moveNoCage),
        for (final target in targets)
          MoveTargetTile(
            target,
            selected: _to == target.view.cage.id,
            onTap: () => setState(() => _to = target.view.cage.id),
          ),
        const SizedBox(height: 8),
        Text(l10n.moveMergeNote(flock)),
        DateButton(
          label: l10n.moveDate,
          date: _date,
          first: source.stay!.since,
          last: widget.data.today,
          onPicked: (d) => setState(() => _date = d),
        ),
        if (tooEarly)
          Text(
            l10n.cageFreeFrom(shortDate(context, free)),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        TextField(
          controller: _reason,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.moveReason,
            hintText: l10n.moveReasonHint,
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.moveSaveNote),
      ],
    );
  }
}
