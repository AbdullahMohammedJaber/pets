import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/fcm/fcm.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/restart_app.dart';
import 'package:pets/util/route.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:pets/view/onboarding/onboarding_page.dart';

/// The white Petly logo on the brand color, then onboarding (first launch)
/// or home (signed in, or as a guest).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // After a language change the app restarts in place: skip the logo wait
    // and the cold-start session work, and go back to the same section.
    final restart = RestartApp.isRestart;
    RestartApp.isRestart = false;
    Future.delayed(
      Duration(milliseconds: restart ? 400 : 1800),
      () => _next(restart: restart),
    );
  }

  Future<void> _next({bool restart = false}) async {
    if (!mounted) return;
    if (restart) {
      // The language is changed from Settings inside the main shell, for a
      // signed-in user or a guest alike, so go back there.
      toRemoveAll(const MainShell());
      return;
    }
    if (HelperAuth.isLoggedIn && !HelperAuth.rememberMe) {
      await HelperAuth.logout();
      unawaited(NotificationService().deleteToken());
    }
    final Widget page;
    if (HelperAuth.isLoggedIn) {
      page = const MainShell();
      // Restored session: no login ran, so register this device again.
      unawaited(UserCaseState().authUseCase.sendPushToken());
    } else if (HelperAuth.onboardingSeen) {
      // Signed out: open the app as a guest; Login opens when needed.
      page = const MainShell();
    } else {
      page = const OnboardingPage();
    }
    toRemoveAll(page);
    // Opens a notification that launched the app, now that the shell is up.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => NotificationService().onAppReady(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: FadeSlideIn(
          offsetY: 0,
          beginScale: 0.9,
          child: SvgPicture.asset(
            AppAssets.logoWhite,
            width: 261.w,
            height: 118.w,
          ),
        ),
      ),
    );
  }
}
