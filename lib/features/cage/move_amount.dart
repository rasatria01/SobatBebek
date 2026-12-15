// P1 kandang (D-2): all the birds of a kandang, or some of them.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';

class MoveAmount extends StatelessWidget {
  const MoveAmount({
    super.key,
    required this.all,
    required this.most,
    required this.cage,
    required this.controller,
    required this.onAll,
    required this.onChanged,
  });

  final bool all;
  final int most;
  final String cage;
  final TextEditingController controller;
  final ValueChanged<bool> onAll;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = parseCount(controller.text) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.moveHowMany, style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(l10n.moveAll(most)),
              selected: all,
              onSelected: (_) => onAll(true),
            ),
            ChoiceChip(
              label: Text(l10n.moveSome),
              selected: !all,
              onSelected: (_) => onAll(false),
            ),
          ],
        ),
        if (!all) ...[
          const SizedBox(height: 8),
          CountField(
            controller: controller,
            label: l10n.moveCount,
            onChanged: (_) => onChanged(),
          ),
          if (typed <= most)
            Text(l10n.moveStays(cage, most - typed))
          else
            Text(
              l10n.placeOverLive(typed - most),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}
