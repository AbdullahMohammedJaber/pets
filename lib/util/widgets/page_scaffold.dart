import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_back_button.dart';

/// Inner pages' frame: the light page with the primary blur behind the status
/// bar, a header (back arrow + centered [title]) and [body].
///
/// By default [body] scrolls inside the page's padding; pass
/// `scrollable: false` when it brings its own scroll view (lists, chat).
/// [bottomBar] stays pinned under the content.
class PageScaffold extends StatelessWidget {
  final String? title;

  /// The 24px bold title of the pet forms instead of the usual 18px one.
  final bool largeTitle;
  final Widget body;
  final bool scrollable;
  final bool showBack;
  final Widget? headerTrailing;
  final Widget? bottomBar;
  final double horizontalPadding;

  const PageScaffold({
    super.key,
    this.title,
    this.largeTitle = false,
    required this.body,
    this.scrollable = true,
    this.showBack = true,
    this.headerTrailing,
    this.bottomBar,
    this.horizontalPadding = 25,
  });

  @override
  Widget build(BuildContext context) {
    final hasHeader = showBack || title != null || headerTrailing != null;
    final pad = EdgeInsets.symmetric(horizontal: horizontalPadding.w);
    Widget content =
        scrollable
            ? SingleChildScrollView(
              padding: pad.copyWith(
                top: (hasHeader ? 24 : 0).h,
                bottom:
                    24.h +
                    (bottomBar == null
                        ? MediaQuery.paddingOf(context).bottom
                        : 0),
              ),
              child: ContentWidth(child: body),
            )
            : Padding(
              padding: EdgeInsets.only(top: (hasHeader ? 24 : 0).h),
              child: body,
            );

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
            bottom: false,
            child: Column(
              children: [
                if (hasHeader)
                  Padding(
                    // The header keeps the design's side margin even when the
                    // body runs edge to edge (horizontalPadding: 0), so the
                    // back arrow never touches the screen's edge.
                    padding: EdgeInsets.fromLTRB(
                      _headerPadding.w,
                      34.h,
                      _headerPadding.w,
                      0,
                    ),
                    child: ContentWidth(child: _header()),
                  )
                else
                  SizedBox(height: 24.h),
                Expanded(child: content),
                if (bottomBar != null) bottomBar!,
              ],
            ),
          ),
        ],
      ),
    );
  }

  double get _headerPadding => horizontalPadding < 18 ? 25 : horizontalPadding;

  Widget _header() {
    return SizedBox(
      height: 28.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showBack)
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppBackButton(),
            ),
          if (title != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 36.w),
              child: Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    largeTitle
                        ? AppTextStyles.roboto(24, weight: FontWeight.w700)
                        : AppTextStyles.roboto(18, weight: FontWeight.w600),
              ),
            ),
          if (headerTrailing != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: headerTrailing,
            ),
        ],
      ),
    );
  }
}

/// A section heading inside pages ("Saved Locations", "Language"...).
class SectionTitle extends StatelessWidget {
  final String text;
  final double size;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.size = 16, this.trailing});

  @override
  Widget build(BuildContext context) {
    final title = Text(
      text,
      style: AppTextStyles.roboto(
        size,
        weight: size >= 18 ? FontWeight.w600 : FontWeight.w500,
        color: AppColors.secondary,
      ),
    );
    if (trailing == null) return title;
    return Row(children: [Expanded(child: title), trailing!]);
  }
}
