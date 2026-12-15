// P1 daily entry (D-3): a count with a button to take one and to add one.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'widgets.dart';

class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;

  /// The parent rebuilds on this, which also refreshes the buttons.
  final ValueChanged<String> onChanged;

  void _set(int value) {
    controller.text = '$value';
    onChanged(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = parseCount(controller.text);
    Widget button(String tooltip, IconData icon, VoidCallback? onPressed) =>
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: IconButton.filledTonal(
            tooltip: tooltip,
            icon: Icon(icon),
            onPressed: onPressed,
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        // Nothing typed stays unknown: taking one away never makes it 0.
        button(
          l10n.stepDown,
          Icons.remove,
          count == null || count == 0 ? null : () => _set(count - 1),
        ),
        Expanded(
          child: CountField(
            controller: controller,
            label: label,
            onChanged: onChanged,
          ),
        ),
        button(l10n.stepUp, Icons.add, () => _set((count ?? 0) + 1)),
      ],
    );
  }
}
