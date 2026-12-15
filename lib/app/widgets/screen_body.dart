// D-3: the scrolling body of a screen, its cards and rows evenly spaced.
import 'package:material_ui/material_ui.dart';

class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Room under the last row for a floating button.
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: children,
    ),
  );
}
