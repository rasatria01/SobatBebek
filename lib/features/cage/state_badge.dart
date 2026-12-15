// P1 kandang (D-2): the state of a kandang, always as a word with an icon.
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cage/state.dart';
import '../../l10n/app_localizations.dart';

String cageStateLabel(AppLocalizations l10n, CageState state) =>
    switch (state) {
      CageState.vet => l10n.caseStatusReferred,
      CageState.turun => l10n.stateTurun,
      CageState.waspada => l10n.stateWaspada,
      CageState.normal => l10n.stateNormal,
      CageState.unrated => l10n.stateUnrated,
      CageState.empty => l10n.stateEmpty,
    };

IconData cageStateIcon(CageState state) => switch (state) {
  CageState.vet => Icons.medical_services,
  CageState.turun => Icons.trending_down,
  CageState.waspada => Icons.warning_amber,
  CageState.normal => Icons.check_circle,
  CageState.unrated => Icons.help_outline,
  CageState.empty => Icons.crop_square,
};

/// The badge of a state: Turun solid, Waspada tinted, Normal and unrated plain,
/// Kosong dashed. A vet case is a row or a card of its own, not a badge.
class StateBadge extends StatelessWidget {
  const StateBadge(this.state, {super.key});

  final CageState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<StatusColors>()!;
    final (Color? fill, Color ink) = switch (state) {
      CageState.vet => (colors.errorContainer, colors.onErrorContainer),
      CageState.turun => (status.drop, status.onDrop),
      CageState.waspada => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      CageState.normal => (null, status.normal),
      CageState.unrated || CageState.empty => (null, colors.onSurfaceVariant),
    };
    final badge = Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(cageStateIcon(state), size: 16, color: ink),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              cageStateLabel(AppLocalizations.of(context), state),
              style: theme.textTheme.labelMedium?.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
    if (state == CageState.empty) {
      return CustomPaint(painter: _DashedStadium(colors.outline), child: badge);
    }
    if (fill == null) return badge;
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: badge,
    );
  }
}

class _DashedStadium extends CustomPainter {
  const _DashedStadium(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 7) {
        canvas.drawPath(metric.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedStadium old) => old.color != color;
}
