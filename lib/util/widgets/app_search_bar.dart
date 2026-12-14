import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_icon.dart';

/// The white pill search field. With [onTap] it's a button that opens the
/// search page instead of taking text. [trailing] sits inside, at the end
/// (e.g. the filter icon of the results page).
class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool autofocus;
  final bool shadow;

  const AppSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.trailing,
    this.autofocus = false,
    this.shadow = false,
  });

  @override
  Widget build(BuildContext context) {
    final hintStyle = AppTextStyles.roboto(14, color: AppColors.grey300);
    final bar = Container(
      height: 48.w,
      padding: EdgeInsetsDirectional.only(start: 21.w, end: 20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.fieldBorder),
        borderRadius: BorderRadius.circular(100),
        boxShadow:
            shadow
                ? const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(0, 1),
                    blurRadius: 4,
                  ),
                ]
                : null,
      ),
      child: Row(
        children: [
          AppIcon(AppAssets.search, size: 20, color: AppColors.grey300),
          SizedBox(width: 4.w),
          Expanded(
            child:
                onTap != null
                    ? Text('general.search_hint'.tr(), style: hintStyle)
                    : TextField(
                      controller: controller,
                      autofocus: autofocus,
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                      textInputAction: TextInputAction.search,
                      cursorColor: AppColors.primary,
                      style: AppTextStyles.roboto(14),
                      decoration: InputDecoration.collapsed(
                        hintText: 'general.search_hint'.tr(),
                        hintStyle: hintStyle,
                      ),
                    ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
    if (onTap == null) return bar;
    return Pressable(onTap: onTap, pressedScale: 0.98, child: bar);
  }
}

/// The round brand-colored filter button next to Home's search.
class FilterButton extends StatelessWidget {
  final VoidCallback onTap;

  const FilterButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: AppIcon(AppAssets.filter, size: 20, color: AppColors.white),
      ),
    );
  }
}
