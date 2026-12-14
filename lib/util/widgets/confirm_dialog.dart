import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';

/// Asks "are you sure?"; resolves to true when confirmed. [destructive]
/// paints the confirm action red (cancel a booking, log out).
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder:
        (context) => Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320.w,
              padding: EdgeInsets.fromLTRB(20.w, 24.w, 20.w, 16.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20.w),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.roboto(18, weight: FontWeight.w600),
                  ),
                  SizedBox(height: 8.w),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.roboto(14, color: AppColors.grey500),
                  ),
                  SizedBox(height: 20.w),
                  Row(
                    children: [
                      Expanded(
                        child: _DialogButton(
                          label: 'general.cancel'.tr(),
                          color: AppColors.fieldBorder,
                          textColor: AppColors.black,
                          onTap: () => Navigator.pop(context, false),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _DialogButton(
                          label: confirmLabel,
                          color:
                              destructive
                                  ? AppColors.danger
                                  : AppColors.primary,
                          textColor: AppColors.white,
                          onTap: () => Navigator.pop(context, true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
  );
  return confirmed ?? false;
}

class _DialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _DialogButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 44.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: AppTextStyles.roboto(
            14,
            weight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
