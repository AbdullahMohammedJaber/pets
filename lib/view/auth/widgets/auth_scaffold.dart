import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/responsive.dart';

/// The auth screens' backdrop: the light grey page with the primary blur
/// glowing behind the status bar. [child] scrolls when the keyboard is up;
/// with [centered] it sits in the middle of the screen like the design's
/// login and sign up, otherwise it starts at the top. On tablets the content
/// keeps a phone-like width.
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final bool centered;
  final double horizontalPadding;

  const AuthScaffold({
    super.key,
    required this.child,
    this.centered = false,
    this.horizontalPadding = 25,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 441.h,
            child: Image.asset(
              AppAssets.authBlur,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding.w,
                      (centered ? 24 : 34).h,
                      horizontalPadding.w,
                      24.h,
                    ),
                    child: Align(
                      alignment:
                          centered ? Alignment.center : Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Responsive.maxContentWidth,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
