// R4 (D-3): the message that sends the farmer to a vet, set apart from
// everything else.
import 'package:material_ui/material_ui.dart';

/// A message that sends the farmer to a vet, set apart from everything else.
class VetCard extends StatelessWidget {
  const VetCard(this.messages, {super.key});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.medical_services,
              size: 32,
              color: colors.onErrorContainer,
            ),
            for (final message in messages) ...[
              const SizedBox(height: 12),
              Text(
                message,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
