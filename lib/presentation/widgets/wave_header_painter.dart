import 'package:flutter/material.dart';

/// Desenha o "cabeçalho" com borda inferior curva e ondas na base.
///
/// - [bottom]: posição Y da borda inferior (anima de 0 → tela cheia → cabeçalho).
/// - [light]: 0 = versão escura (gradiente azul/verde da abertura),
///            1 = versão clara (cabeçalho da tela de login).
///
/// As ondas são desenhadas por código. Se quiser usar a arte exata do Figma,
/// exporte como PNG e troque o método [_waves] por um drawImage.
class WaveHeaderPainter extends CustomPainter {
  const WaveHeaderPainter({required this.bottom, required this.light});

  final double bottom;
  final double light;

  static const _darkFill = [
    Color(0xFF0B3F86),
    Color(0xFF0A6A92),
    Color(0xFF10B66F),
  ];
  static const _lightFill = [
    Color(0xFFB4DAF6),
    Color(0xFFD9ECFA),
    Color(0xFFF3F9FE),
  ];

  Path _shape(double w) {
    final left = bottom - 34;
    final right = bottom - 70;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, right < 0 ? 0 : right)
      ..quadraticBezierTo(w * 0.55, bottom + 40, 0, left < 0 ? 0 : left)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (bottom <= 0) return;
    final w = size.width;
    final path = _shape(w);

    if (light > 0.01) {
      canvas.drawShadow(
        path,
        Colors.black.withValues(alpha: 0.6),
        9 * light,
        false,
      );
    }

    final colors = List.generate(
      3,
      (i) => Color.lerp(_darkFill[i], _lightFill[i], light)!,
    );
    final rect = Rect.fromLTWH(0, 0, w, bottom + 40);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipPath(path);
    _waves(canvas, w);
    canvas.restore();
  }

  Color _mix(Color dark, Color lightColor) =>
      Color.lerp(dark, lightColor, light)!;

  void _waves(Canvas canvas, double w) {
    final y = bottom;
    final area = Rect.fromLTWH(0, y - 200, w, 300);

    Shader grad(Color a, Color b) =>
        LinearGradient(colors: [a, b]).createShader(area);

    // Onda larga (fundo)
    final p1 = Path()
      ..moveTo(0, y - 120)
      ..cubicTo(w * 0.30, y - 185, w * 0.62, y - 70, w, y - 135)
      ..lineTo(w, y + 100)
      ..lineTo(0, y + 100)
      ..close();
    canvas.drawPath(
      p1,
      Paint()
        ..shader = grad(
          _mix(const Color(0x6600A8E8), const Color(0xCC84CBF6)),
          _mix(const Color(0x6600D088), const Color(0xCC52E3A6)),
        ),
    );

    // Onda intermediária
    final p2 = Path()
      ..moveTo(0, y - 70)
      ..cubicTo(w * 0.35, y - 120, w * 0.68, y - 25, w, y - 90)
      ..lineTo(w, y + 100)
      ..lineTo(0, y + 100)
      ..close();
    canvas.drawPath(
      p2,
      Paint()
        ..shader = grad(
          _mix(const Color(0x9000B8F0), const Color(0xFF2E9BEA)),
          _mix(const Color(0x9900E58F), const Color(0xFF16D17E)),
        ),
    );

    // Brilho verde à direita
    final p4 = Path()
      ..moveTo(w * 0.35, y + 30)
      ..cubicTo(w * 0.62, y - 20, w * 0.85, y - 60, w, y - 150)
      ..lineTo(w, y + 100)
      ..lineTo(w * 0.35, y + 100)
      ..close();
    canvas.drawPath(
      p4,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x0022E58A), Color(0xD922E58A)],
        ).createShader(Rect.fromLTWH(w * 0.35, y - 150, w * 0.65, 250)),
    );

    // Fio de luz
    final streak = Path()
      ..moveTo(0, y - 28)
      ..cubicTo(w * 0.38, y - 78, w * 0.70, y - 40, w, y - 150);
    canvas.drawPath(
      streak,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0xCCFFFFFF), Color(0xFF3DF0A0)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromLTWH(0, y - 150, w, 150)),
    );
  }

  @override
  bool shouldRepaint(WaveHeaderPainter old) =>
      old.bottom != bottom || old.light != light;
}
