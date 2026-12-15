// D-3: says the records are the example ones.
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../l10n/app_localizations.dart';

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SectionCard(
      color: colors.tertiaryContainer,
      children: [
        Row(
          spacing: 12,
          children: [
            Icon(Icons.science, color: colors.onTertiaryContainer),
            Expanded(
              child: Text(
                AppLocalizations.of(context).demoBanner,
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
