import 'package:flutter/material.dart';

/// Círculo com gradiente, faixas diagonais translúcidas e ícone branco
/// (o "ícone da categoria" do protótipo).
class GlossyIconCircle extends StatelessWidget {
  const GlossyIconCircle({
    super.key,
    required this.icon,
    required this.gradient,
    this.size = 80,
  });

  final IconData icon;
  final Gradient gradient;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
            const CustomPaint(painter: _SheenPainter()),
            Center(child: Icon(icon, color: Colors.white, size: size * 0.55)),
          ],
        ),
      ),
    );
  }
}

class _SheenPainter extends CustomPainter {
  const _SheenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final band1 = Path()
      ..moveTo(w * 0.10, h)
      ..lineTo(w * 0.70, 0)
      ..lineTo(w * 0.92, 0)
      ..lineTo(w * 0.32, h)
      ..close();
    canvas.drawPath(band1, Paint()..color = Colors.white.withValues(alpha: 0.08));

    final band2 = Path()
      ..moveTo(w * 0.45, h)
      ..lineTo(w, h * 0.18)
      ..lineTo(w, h * 0.45)
      ..lineTo(w * 0.72, h)
      ..close();
    canvas.drawPath(band2, Paint()..color = Colors.white.withValues(alpha: 0.06));

    final glow = Rect.fromCircle(center: Offset(w * 0.3, h * 0.2), radius: w * 0.6);
    canvas.drawRect(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(glow),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
