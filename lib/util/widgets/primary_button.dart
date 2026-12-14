import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_loader.dart';
import 'package:pets/util/widgets/cropped_image.dart';

/// The app's filled call-to-action: a primary pill with the label centered and
/// the white paw badge at its end. While [loading] it shows
/// [AppLoader.button] and ignores taps; when not [enabled] it is dimmed and
/// ignores taps.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final bool enabled;

  /// Design height; the badge keeps a 4px inset (52 → 44 badge, 45 → 37).
  final double height;
  final double fontSize;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.enabled = true,
    this.height = 52,
    this.fontSize = 18,
  });

  /// The smaller button of cards (e.g. a clinic's "View Profile").
  const PrimaryButton.small({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.enabled = true,
  }) : height = 45,
       fontSize = 16;

  @override
  Widget build(BuildContext context) {
    final inset = 4.w;
    return Pressable(
      onTap: loading || !enabled ? null : onTap,
      pressedScale: 0.98,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          height: height.w,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                // Keeps a long label clear of the badge.
                padding: EdgeInsets.symmetric(horizontal: height.w),
                child: AppStateSwitcher(
                  child:
                      loading
                          ? AppLoader.button(
                            key: const ValueKey('loading'),
                            size: 26.w,
                          )
                          : Text(
                            label,
                            key: const ValueKey('label'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.roboto(
                              fontSize,
                              weight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                ),
              ),
              PositionedDirectional(
                end: inset,
                top: inset,
                bottom: inset,
                child: _PawBadge(size: height - 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PawBadge extends StatelessWidget {
  /// Design size of the circle; the paw scales with it (44 → 21×26).
  final double size;

  const _PawBadge({required this.size});

  @override
  Widget build(BuildContext context) {
    final scale = size / 44;
    return Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
      ),
      child: CroppedImage(
        asset: AppAssets.pawButton,
        width: (21 * scale).w,
        height: (26 * scale).w,
        widthFactor: 1.3355,
        heightFactor: 1.06,
        left: -0.1885,
        top: -0.0363,
      ),
    );
  }
}
