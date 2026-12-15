// P1 kandang (D-3): how many kandang are in each state the design counts.
import 'package:material_ui/material_ui.dart';

import '../../domain/cage/state.dart';
import 'cage_view.dart';
import 'state_badge.dart';

class StateCounts extends StatelessWidget {
  const StateCounts(this.views, {super.key});

  final List<CageView> views;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final state in const [
          CageState.turun,
          CageState.waspada,
          CageState.normal,
          CageState.empty,
        ])
          SizedBox(
            width: (box.maxWidth - 8) / 2,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StateBadge(state),
                    Text(
                      '${views.where((v) => v.state == state).length}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
