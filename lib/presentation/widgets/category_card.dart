import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/request_category.dart';
import 'glossy_icon_circle.dart';

/// Card "vidro" da categoria. Efeitos: ripple verde, encolhe ao pressionar
/// (com sombra mais curta) e vibração leve no toque.
class CategoryCard extends StatefulWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final RequestCategory category;
  final VoidCallback onTap;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    const radius = BorderRadius.all(Radius.circular(24));

    return Semantics(
      button: true,
      label: '${category.title}. ${category.subtitle}',
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 180,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF9F9F9), Color(0xFFECECEC)],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.2,
            ),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.9),
                      blurRadius: 6,
                      offset: const Offset(-2, -2),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                splashColor: AppColors.green.withValues(alpha: 0.15),
                highlightColor: Colors.transparent,
                onHighlightChanged: (value) => setState(() => _pressed = value),
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 18, 10, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlossyIconCircle(
                        icon: category.icon,
                        gradient: category.gradient,
                      ),
                      const Spacer(),
                      Text(category.title, style: AppTextStyles.categoryTitle),
                      const SizedBox(height: 2),
                      Text(
                        category.subtitle,
                        style: AppTextStyles.categorySubtitle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
