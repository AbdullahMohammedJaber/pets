import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/responsive.dart';

/// The design's 24px arrow, mirrored in RTL. Pops the page by default.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const AppBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Pressable(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Transform.flip(
        flipX: rtl,
        child: SvgPicture.asset(AppAssets.arrowLeft, width: 24.w, height: 24.w),
      ),
    );
  }
}
