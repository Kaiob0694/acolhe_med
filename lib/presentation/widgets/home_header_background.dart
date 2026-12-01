import 'package:flutter/material.dart';

/// Fundo do topo da home: gradiente azul-claro com manchas verde-água,
/// brilho suave e borda inferior levemente curva.
class HomeHeaderBackground extends StatelessWidget {
  const HomeHeaderBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _HeaderBgPainter());
  }
}

class _HeaderBgPainter extends CustomPainter {
  const _HeaderBgPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h - 22)
      ..quadraticBezierTo(w * 0.5, h + 14, 0, h - 12)
      ..close();

    canvas.save();
    canvas.clipPath(path);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA6D2F4), Color(0xFFD3E8F7), Color(0xFFE9F1F6)],
        ).createShader(rect),
    );

    void blob(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    blob(Offset(w * 0.88, h * 0.02), w * 0.55, const Color(0xAA6FD8C4));
    blob(Offset(w * 0.05, h * 0.10), w * 0.50, const Color(0x887FBEF2));
    blob(Offset(w * 0.45, h * 0.62), w * 0.60, const Color(0xAAFFFFFF));

    final swoosh = Path()
      ..moveTo(-10, h * 0.28)
      ..cubicTo(w * 0.3, h * 0.05, w * 0.6, h * 0.40, w + 10, h * 0.10);
    canvas.drawPath(
      swoosh,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..color = Colors.white.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
