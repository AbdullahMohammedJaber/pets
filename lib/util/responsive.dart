import 'package:flutter/widgets.dart';

/// Scales the design's pixel values (a 393 × 852 frame) to the current
/// screen. Call [init] once per build of the app (done in `MaterialApp.builder`)
/// and write sizes as `16.w`, `24.h`, `14.sp`:
///
/// - `.w` — widths, paddings and component sizes (buttons, icons, fields):
///   follows the screen width.
/// - `.h` — vertical gaps and positions: follows the screen height, so short
///   phones get a tighter layout instead of overflowing.
/// - `.sp` — font sizes: follows the width, within a narrower range so text
///   stays readable.
///
/// Every factor is clamped, so tablets get a slightly larger phone layout
/// (with forms capped at [maxContentWidth]) rather than a blown-up one.
class Responsive {
  Responsive._();

  static const double designWidth = 393;
  static const double designHeight = 852;

  /// Widest a form or a column of content gets on tablets.
  static const double maxContentWidth = 480;

  static Size _size = const Size(designWidth, designHeight);
  static double _w = 1;
  static double _h = 1;
  static double _sp = 1;

  static void init(BuildContext context) {
    _size = MediaQuery.sizeOf(context);
    final width = _size.width.clamp(0, maxContentWidth * 1.4);
    _w = (width / designWidth).clamp(0.8, 1.3);
    _h = (_size.height / designHeight).clamp(0.75, 1.3);
    _sp = (width / designWidth).clamp(0.85, 1.2);
  }

  static Size get size => _size;

  static bool get isTablet => _size.shortestSide >= 600;
}

extension ResponsiveNum on num {
  double get w => this * Responsive._w;

  double get h => this * Responsive._h;

  double get sp => this * Responsive._sp;
}

/// Centers [child] and caps its width at [Responsive.maxContentWidth], so
/// forms don't stretch across a tablet.
class ContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      // As tall as the content, so it also fits in bottom bars and lists.
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
