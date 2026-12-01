import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'acolhemed_logo.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.patientName,
    required this.notifications,
    required this.onNotificationsTap,
    required this.onLogoutTap,
  });

  final String patientName;
  final int notifications;
  final VoidCallback onNotificationsTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const AcolheMedLogo(height: 46),
            Row(
              children: [
                IconButton(
                  tooltip: AppStrings.logout,
                  onPressed: onLogoutTap,
                  icon: Icon(
                    Icons.logout,
                    size: 22,
                    color: AppColors.blue.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 2),
                _NotificationButton(
                  count: notifications,
                  onTap: onNotificationsTap,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('${AppStrings.greeting}, $patientName!',
            style: AppTextStyles.greeting),
        const SizedBox(height: 2),
        const Padding(
          padding: EdgeInsets.only(left: 3),
          child: SizedBox(
            width: 190,
            child: Text(AppStrings.howCanWeHelp,
                style: AppTextStyles.greetingSub),
          ),
        ),
      ],
    );
  }
}

/// Sino verde com gradiente. Efeitos: balança de tempos em tempos quando há
/// notificação, e encolhe ao pressionar.
class _NotificationButton extends StatefulWidget {
  const _NotificationButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  State<_NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<_NotificationButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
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
    const radius = BorderRadius.all(Radius.circular(20));

    return AnimatedScale(
      scale: _pressed ? 0.92 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF22C97B), Color(0xFF0F8F5C)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.green.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            splashColor: Colors.white.withValues(alpha: 0.25),
            highlightColor: Colors.transparent,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final t = _controller.value;
                    final angle = (widget.count > 0 && t < 0.15)
                        ? math.sin(t / 0.15 * math.pi * 5) *
                            0.35 *
                            (1 - t / 0.15)
                        : 0.0;
                    return Transform.rotate(
                      angle: angle,
                      alignment: Alignment.topCenter,
                      child: child,
                    );
                  },
                  child: const Icon(
                    Icons.notifications_none,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
                if (widget.count > 0)
                  Positioned(
                    top: 14,
                    right: 16,
                    child: Container(
                      width: 15,
                      height: 15,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.badge,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${widget.count}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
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
  }
}
