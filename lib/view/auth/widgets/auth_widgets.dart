import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';

/// Screen title with its grey subtitle. [subtitle] can be any widget, e.g.
/// rich text that highlights the email the code was sent to.
class AuthTitle extends StatelessWidget {
  final String title;
  final Widget subtitle;

  AuthTitle({super.key, required this.title, required String subtitle})
    : subtitle = Text(subtitle, style: subtitleStyle);

  const AuthTitle.rich({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static TextStyle get subtitleStyle =>
      AppTextStyles.roboto(14, color: AppColors.grey500);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTextStyles.roboto(24, weight: FontWeight.w700)),
        SizedBox(height: 8.h),
        subtitle,
      ],
    );
  }
}

/// The "—— Or ——" separator.
class OrDivider extends StatelessWidget {
  final String label;

  const OrDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _Line()),
        SizedBox(width: 16.73.w),
        Text(
          label,
          style: AppTextStyles.inter(
            12.55,
            color: AppColors.grey200,
            lineHeight: 18.82,
            letterSpacing: -0.13,
          ),
        ),
        SizedBox(width: 16.73.w),
        const Expanded(child: _Line()),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1.05, color: AppColors.grey200);
  }
}

/// "Question? Action" line under the forms (sign up, login, resend).
class AuthPromptLink extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback? onTap;

  const AuthPromptLink({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6.27.w,
      children: [
        Text(
          text,
          style: AppTextStyles.inter(
            12.55,
            weight: FontWeight.w500,
            color: AppColors.grey500,
            lineHeight: 17.57,
            letterSpacing: -0.13,
          ),
        ),
        Pressable(
          onTap: onTap,
          child: Text(
            action,
            style: AppTextStyles.inter(
              12.55,
              weight: FontWeight.w600,
              color: onTap == null ? AppColors.grey300 : AppColors.primary,
              lineHeight: 17.57,
              letterSpacing: -0.13,
            ),
          ),
        ),
      ],
    );
  }
}
