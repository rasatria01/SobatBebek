// D-1: the SobatBebek mark, an egg that is also a duck. Drawn from the design
// system's 96 x 96 paths, so it needs no image asset.
import 'package:material_ui/material_ui.dart';

/// Decorative: whatever stands next to it names the app.
class LogoMark extends StatelessWidget {
  const LogoMark({this.size = 24, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _LogoPainter());
}

// Fixed brand colours, the same in light and dark. Not for other UI. The launcher
// icon (android/app/src/main/res) repeats them and these shapes.
const _deep = Color(0xFF1F5A66);
const _yolk = Color(0xFFF2A516);
const _egg = Color(0xFFCFE7E1);

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96, size.height / 96);

    final body = Path()
      ..moveTo(44, 8)
      ..cubicTo(24, 8, 12, 40, 12, 60)
      ..cubicTo(12, 79, 26, 90, 44, 90)
      ..cubicTo(62, 90, 76, 79, 76, 60)
      ..cubicTo(76, 40, 64, 8, 44, 8)
      ..close();
    canvas.drawPath(body, Paint()..color = _deep);

    final bill = Path()
      ..moveTo(66, 44)
      ..cubicTo(78, 41, 92, 44, 92, 51)
      ..cubicTo(92, 58, 80, 59, 68, 57)
      ..close();
    canvas.drawPath(bill, Paint()..color = _yolk);

    canvas.drawCircle(const Offset(54, 35), 5, Paint()..color = _egg);

    // The smile doubles as a wing.
    final smile = Path()
      ..moveTo(24, 66)
      ..cubicTo(32, 74, 48, 74, 58, 66);
    canvas.drawPath(
      smile,
      Paint()
        ..color = _egg
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
