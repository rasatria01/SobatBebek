// D-3: one row of a list, as a card. A vet row is set apart in red.
import 'package:material_ui/material_ui.dart';

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.badge,
    this.onTap,
    this.vet = false,
  });

  final String title;
  final String? subtitle;
  final IconData? leading;

  /// A status, beside the text, or under it when the text is large.
  final Widget? badge;
  final VoidCallback? onTap;
  final bool vet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = vet ? colors.onErrorContainer : colors.onSurface;
    final muted = vet ? colors.onErrorContainer : colors.onSurfaceVariant;
    final large = MediaQuery.textScalerOf(context).scale(10) > 13;
    return Card(
      margin: EdgeInsets.zero,
      color: vet ? colors.errorContainer : null,
      shape: vet
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              spacing: 8,
              children: [
                if (leading case final icon?) Icon(icon, size: 28, color: ink),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: ink,
                          fontWeight: vet ? FontWeight.w700 : null,
                        ),
                      ),
                      if (subtitle case final line?)
                        Text(
                          line,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: muted,
                            fontWeight: vet ? FontWeight.w600 : null,
                          ),
                        ),
                      if (large && badge != null) badge!,
                    ],
                  ),
                ),
                if (!large) ?badge,
                if (onTap != null) Icon(Icons.chevron_right, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
