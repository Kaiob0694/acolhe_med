import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';

/// Logo que aparece em duas etapas (como no protótipo):
/// 1) só o ícone do coração; 2) o texto "AcolheMed" + slogan é revelado
/// da esquerda para a direita, enquanto o conjunto se recentraliza.
///
/// Usa `assets/images/logo.png` (logo completo). O ícone ocupa a parte
/// esquerda da imagem — ajuste [AppAssets.logoIconFraction] se cortar errado.
class AnimatedAcolheMedLogo extends StatelessWidget {
  const AnimatedAcolheMedLogo({
    super.key,
    this.iconProgress = 1,
    this.wordProgress = 1,
    this.height = 64,
  });

  /// 0..1 — fade/zoom do ícone.
  final double iconProgress;

  /// 0..1 — revelação do texto.
  final double wordProgress;

  final double height;

  @override
  Widget build(BuildContext context) {
    final factor = AppAssets.logoIconFraction +
        (1 - AppAssets.logoIconFraction) * wordProgress;

    return Opacity(
      opacity: iconProgress.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: 0.85 + 0.15 * iconProgress,
        child: ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: factor,
            child: Image.asset(
              AppAssets.logo,
              height: height,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _FallbackLogo(height: height),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo provisório (desenhado em código) enquanto o PNG não existe.
class _FallbackLogo extends StatelessWidget {
  const _FallbackLogo({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final width = height * 3.6;
    final iconWidth = width * AppAssets.logoIconFraction;

    return SizedBox(
      width: width,
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: iconWidth,
            child: Center(
              child: SizedBox.square(
                dimension: iconWidth,
                child: const CustomPaint(painter: _HeartPeoplePainter()),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: height * 0.52,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Acolhe',
                            style: TextStyle(color: Color(0xFF0B2E7A)),
                          ),
                          TextSpan(
                            text: 'Med',
                            style: TextStyle(color: Color(0xFF18A84A)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppStrings.slogan,
                      style: TextStyle(
                        fontSize: height * 0.14,
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF0B2E7A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartPeoplePainter extends CustomPainter {
  const _HeartPeoplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final heart = Path()
      ..moveTo(w * 0.5, h * 0.93)
      ..cubicTo(w * 0.10, h * 0.66, w * 0.02, h * 0.46, w * 0.14, h * 0.36)
      ..cubicTo(w * 0.26, h * 0.26, w * 0.42, h * 0.34, w * 0.5, h * 0.50)
      ..cubicTo(w * 0.58, h * 0.34, w * 0.74, h * 0.26, w * 0.86, h * 0.36)
      ..cubicTo(w * 0.98, h * 0.46, w * 0.90, h * 0.66, w * 0.5, h * 0.93);

    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [Color(0xFF18B04A), Color(0xFF1B5FB4)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawCircle(
      Offset(w * 0.22, h * 0.12),
      w * 0.09,
      Paint()..color = const Color(0xFF18B04A),
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.12),
      w * 0.09,
      Paint()..color = const Color(0xFF1E88E5),
    );

    // Cruz
    final center = Offset(w * 0.5, h * 0.58);
    final arm = w * 0.36;
    final thick = w * 0.15;
    void plus(double grow, Color color) {
      final paint = Paint()..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: center, width: arm + grow, height: thick + grow),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: center, width: thick + grow, height: arm + grow),
          const Radius.circular(2),
        ),
        paint,
      );
    }

    plus(w * 0.06, Colors.white);
    plus(0, const Color(0xFF1673CF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
