// D-3: two inputs side by side, one under the other when the text is large.
import 'package:material_ui/material_ui.dart';

import 'large_text.dart';

class TwoUp extends StatelessWidget {
  const TwoUp(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }
}
