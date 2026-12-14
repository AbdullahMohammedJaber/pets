import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/auth/login_page.dart';

/// Opens Login on top of the current screen; signing in there replaces the
/// whole stack with the signed-in app.
void openLogin(BuildContext context) => To(context, const LoginPage());

/// True when signed in. A guest is asked to log in first (and taken to
/// Login if they agree), and false is returned.
Future<bool> requireLogin(BuildContext context) async {
  if (HelperAuth.isLoggedIn) return true;
  final ok = await showConfirmDialog(
    context,
    title: 'guest.login_required_title'.tr(),
    message: 'guest.login_required_message'.tr(),
    confirmLabel: 'guest.login'.tr(),
  );
  if (ok && context.mounted) openLogin(context);
  return false;
}

/// Shown inside a page whose data needs an account (the server answered
/// 401): [message] explains why, with a button to Login.
class LoginRequiredView extends StatelessWidget {
  final String message;

  const LoginRequiredView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 24.h),
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              alignment: Alignment.center,
              margin: EdgeInsets.only(bottom: 16.h),
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_outline_rounded,
                size: 30.w,
                color: AppColors.primary,
              ),
            ),
            Text(
              'guest.login_required_title'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.roboto(
                18,
                weight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.roboto(14, color: AppColors.grey500),
            ),
            SizedBox(height: 20.h),
            PrimaryButton(
              label: 'guest.login'.tr(),
              onTap: () => openLogin(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a guest sees on a tab that needs an account (Notifications,
/// Bookings, Messages, Profile): a prompt to log in or sign up.
class GuestTabView extends StatelessWidget {
  const GuestTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      showBack: false,
      scrollable: false,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 21.w),
          child: ContentWidth(
            child: EmptyView(
              image: AppAssets.successEmblem,
              imageSize: 200,
              title: 'guest.tab_title'.tr(),
              actionLabel: 'guest.login'.tr(),
              onAction: () => openLogin(context),
            ),
          ),
        ),
      ),
    );
  }
}
