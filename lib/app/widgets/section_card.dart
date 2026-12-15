// D-3: a card that groups what belongs together, with an optional heading.
import 'package:material_ui/material_ui.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.color,
    required this.children,
  });

  final String? title;
  final Color? color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: color,
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (title case final title?)
            Text(title, style: Theme.of(context).textTheme.titleSmall),
          ...children,
        ],
      ),
    ),
  );
}
