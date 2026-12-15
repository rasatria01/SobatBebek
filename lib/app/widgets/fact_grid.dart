// D-3: labelled figures as tiles, two to a row, one when the text is large.
import 'package:material_ui/material_ui.dart';

class FactGrid extends StatelessWidget {
  const FactGrid(this.facts, {super.key});

  /// Label and value.
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final theme = Theme.of(context);
      final columns = MediaQuery.textScalerOf(context).scale(10) > 13 ? 1 : 2;
      final width = (box.maxWidth - 8 * (columns - 1)) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, value) in facts)
            SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(value, style: theme.textTheme.titleSmall),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
