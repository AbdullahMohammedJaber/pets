import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/responsive.dart';

/// An SVG icon from `assets/icons`, [size] in design pixels. [color]
/// recolors single-color icons; leave it out for multi-color ones.
class AppIcon extends StatelessWidget {
  final String asset;
  final double size;
  final Color? color;

  const AppIcon(this.asset, {super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size.w,
      height: size.w,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}

/// The small chevron of list rows and fields, pointing to the reading end
/// (or down with [down]).
class AppChevron extends StatelessWidget {
  final double size;
  final Color color;
  final bool down;

  const AppChevron({
    super.key,
    this.size = 16,
    this.color = AppColors.primary,
    this.down = false,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RotatedBox(
      quarterTurns: down ? 0 : (rtl ? 1 : 3),
      child: AppIcon(AppAssets.chevronDown, size: size, color: color),
    );
  }
}
