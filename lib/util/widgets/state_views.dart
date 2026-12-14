import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_loader.dart';
import 'package:pets/util/widgets/guest_views.dart';
import 'package:pets/util/widgets/primary_button.dart';

/// Centered loader for a screen or section that's loading.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h),
      child: const AppLoader.page(),
    );
  }
}

/// A failed load: the message and a retry link. When the server answered
/// 401 ([statusCode]), a prompt to log in is shown instead, explained by
/// [loginMessage].
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final int? statusCode;
  final String? loginMessage;

  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.statusCode,
    this.loginMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (statusCode == 401) {
      return Center(
        child: SingleChildScrollView(
          child: ContentWidth(
            child: LoginRequiredView(
              message: loginMessage ?? 'guest.login_required_message'.tr(),
            ),
          ),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 48.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.roboto(14, color: AppColors.grey500),
            ),
            SizedBox(height: 12.h),
            Pressable(
              onTap: onRetry,
              child: Text(
                'general.retry'.tr(),
                style: AppTextStyles.roboto(
                  14,
                  weight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Illustration, title and an optional call-to-action — the design's empty
/// lists ("No Bookings Yet") and result screens.
class EmptyView extends StatelessWidget {
  final String image;
  final double imageSize;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const EmptyView({
    super.key,
    required this.image,
    required this.title,
    this.imageSize = 305,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeSlideIn(
          offsetY: 0,
          beginScale: 0.8,
          child: Image.asset(image, width: imageSize.w, height: imageSize.w),
        ),
        SizedBox(height: 12.h),
        FadeSlideIn(
          delay: AppMotion.stagger * 2,
          offsetY: 16,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.roboto(24, weight: FontWeight.w700),
          ),
        ),
        if (actionLabel != null) ...[
          SizedBox(height: 24.h),
          FadeSlideIn(
            delay: AppMotion.stagger * 3,
            offsetY: 16,
            child: PrimaryButton(label: actionLabel!, onTap: onAction),
          ),
        ],
        if (secondaryLabel != null) ...[
          SizedBox(height: 24.h),
          Pressable(
            onTap: onSecondary,
            child: Text(
              secondaryLabel!,
              style: AppTextStyles.roboto(
                16,
                weight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
