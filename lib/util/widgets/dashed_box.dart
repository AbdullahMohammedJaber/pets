import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_colors.dart';

/// [child] inside a dashed rounded outline, like the pet photo picker.
class DashedBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final double dash;
  final Color color;
  final Color background;

  const DashedBox({
    super.key,
    required this.child,
    this.radius = 5,
    this.dash = 7.25,
    this.color = AppColors.grey200,
    this.background = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashPainter(
        radius: radius,
        dash: dash,
        color: color,
        background: background,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  final double radius;
  final double dash;
  final Color color;
  final Color background;

  _DashPainter({
    required this.radius,
    required this.dash,
    required this.color,
    required this.background,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(radius),
    );
    canvas.drawRRect(rect, Paint()..color = background);
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      for (double d = 0; d < metric.length; d += dash * 2) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) =>
      old.color != color || old.radius != radius || old.dash != dash;
}
