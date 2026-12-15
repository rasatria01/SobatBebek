// P1 kandang (D-2): a kandang birds could go to, and why not.
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/rules.dart';
import '../../l10n/app_localizations.dart';
import 'cage_view.dart';

class MoveTarget {
  const MoveTarget._(this.view, this.block, this.over);

  factory MoveTarget.of(
    CageView source,
    CageView target, {
    required int moving,
  }) {
    final stay = target.stay;
    final same = stay?.cohortId == source.stay!.cohortId;
    final block = targetBlock(
      cohortId: source.stay!.cohortId,
      occupant: stay == null
          ? null
          : (cohortId: stay.cohortId, birds: target.birds),
      sick: target.sick,
    );
    // Parts of a batch coming together hold no more than its live birds.
    var total = target.birds + moving;
    final live = source.cohort!.summary.live;
    if (same && total > live) total = live;
    return MoveTarget._(
      target,
      block,
      overCapacity(
        capacity: target.cage.capacity,
        present: 0,
        incoming: moving == 0 ? 0 : total,
      ),
    );
  }

  final CageView view;
  final TargetBlock? block;
  final int over; // birds that do not fit
}

class MoveTargetTile extends StatelessWidget {
  const MoveTargetTile(
    this.target, {
    super.key,
    required this.selected,
    required this.onTap,
  });

  final MoveTarget target;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = target.view;
    final capacity = view.cage.capacity;
    final flock = view.cohort?.summary.cohort.name;
    final blocked = target.block != null;
    final about = flock == null
        ? capacity == null
              ? l10n.stateEmpty
              : l10n.cageEmptyCapacity(capacity)
        : capacity == null
        ? l10n.flockAndCount(flock, view.birds)
        : l10n.cageOccupiedOf(flock, view.birds, capacity);
    final (title, reason) = switch (target.block) {
      TargetBlock.sick => (
        l10n.moveSickTitle(view.cage.name),
        l10n.moveSickBody(flock!),
      ),
      TargetBlock.otherCohort => (
        view.cage.name,
        // A sick kandang of another batch says so too.
        view.sick ? l10n.moveSickBody(flock!) : l10n.moveOtherFlock(flock!),
      ),
      null => (
        view.cage.name,
        target.over > 0 ? l10n.moveNoFit(target.over) : null,
      ),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: !blocked,
      selected: selected && !blocked,
      leading: Icon(
        blocked
            ? Icons.block
            : selected
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
      ),
      title: Text(title),
      subtitle: Text([about, ?reason].join('\n')),
      onTap: blocked ? null : onTap,
    );
  }
}
