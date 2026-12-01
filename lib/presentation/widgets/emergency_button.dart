import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Botão de emergência com efeitos:
///  - brilho (glow) pulsando em volta;
///  - faixa de luz que atravessa o botão;
///  - sininho que balança de tempos em tempos;
///  - encolhe ao pressionar + vibração forte no toque.
/// Os efeitos param sozinhos se o aparelho estiver com "reduzir animações".
class EmergencyButton extends StatefulWidget {
  const EmergencyButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<EmergencyButton> createState() => _EmergencyButtonState();
}

class _EmergencyButtonState extends State<EmergencyButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(24));

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final pulse = (math.sin(t * 2 * math.pi) + 1) / 2;
        final shake = t < 0.2
            ? math.sin(t / 0.2 * math.pi * 6) * 0.22 * (1 - t / 0.2)
            : 0.0;
        final shine = ((t - 0.45) / 0.35).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: AppStrings.emergency,
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.greenLight
                        .withValues(alpha: 0.20 + 0.25 * pulse),
                    blurRadius: 16 + 16 * pulse,
                    spreadRadius: 1 + 2 * pulse,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.emergencyGradient,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _EmergencySheenPainter(shine: shine),
                      ),
                    ),
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          splashColor: Colors.white.withValues(alpha: 0.25),
                          highlightColor: Colors.transparent,
                          onHighlightChanged: (v) =>
                              setState(() => _pressed = v),
                          onTap: () {
                            HapticFeedback.heavyImpact();
                            widget.onPressed();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.rotate(
                                angle: shake,
                                child: const Icon(
                                  Icons.notifications_active_outlined,
                                  color: Colors.white,
                                  size: 48,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                AppStrings.emergency,
                                style: AppTextStyles.emergency,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmergencySheenPainter extends CustomPainter {
  const _EmergencySheenPainter({required this.shine});

  /// 0..1 — posição da faixa de luz (0 ou 1 = fora do botão).
  final double shine;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Curvas translúcidas fixas (efeito "vidro" do protótipo)
    final swoosh1 = Path()
      ..moveTo(0, h * 0.75)
      ..cubicTo(w * 0.25, h * 0.30, w * 0.55, h * 0.95, w, h * 0.25)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      swoosh1,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );

    final swoosh2 = Path()
      ..moveTo(w * 0.30, h)
      ..cubicTo(w * 0.55, h * 0.55, w * 0.80, h * 0.85, w, h * 0.45)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      swoosh2,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );

    // Faixa de luz em movimento
    if (shine > 0 && shine < 1) {
      final x = -w * 0.3 + (w * 1.6) * shine;
      const bandWidth = 70.0;
      final band = Path()
        ..moveTo(x, 0)
        ..lineTo(x + bandWidth, 0)
        ..lineTo(x + bandWidth - 28, h)
        ..lineTo(x - 28, h)
        ..close();
      canvas.drawPath(
        band,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.38),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(x - 28, 0, bandWidth + 28, h)),
      );
    }
  }

  @override
  bool shouldRepaint(_EmergencySheenPainter old) => old.shine != shine;
}
