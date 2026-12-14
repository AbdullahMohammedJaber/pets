import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/responsive.dart';

/// The design's white card: thin light border and 10px corners. Tappable
/// with [onTap].
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 10,
    this.onTap,
    this.color = AppColors.white,
    this.borderColor = AppColors.fieldBorder,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.w),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor, width: 1.06),
        borderRadius: BorderRadius.circular(radius.w),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Pressable(onTap: onTap, pressedScale: 0.98, child: card);
  }
}
