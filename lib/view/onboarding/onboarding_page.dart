import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/cropped_image.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/main/main_shell.dart';

/// One onboarding slide: its photo (cropped as in the design) and its texts.
class _Slide {
  final String image;

  /// The photo's height in the 393px-wide design frame.
  final double imageHeight;

  /// Gap between the photo's bottom edge and the dots.
  final double gapAboveContent;
  final double widthFactor;
  final double heightFactor;
  final double left;
  final double top;
  final String key;

  const _Slide({
    required this.image,
    required this.imageHeight,
    required this.gapAboveContent,
    required this.widthFactor,
    required this.heightFactor,
    required this.left,
    required this.top,
    required this.key,
  });
}

const _slides = [
  _Slide(
    image: AppAssets.onboarding1,
    imageHeight: 294,
    gapAboveContent: 0,
    widthFactor: 1.1221,
    heightFactor: 1,
    left: -0.0611,
    top: 0,
    key: 'onboarding.care',
  ),
  _Slide(
    image: AppAssets.onboarding2,
    imageHeight: 335,
    gapAboveContent: 1,
    widthFactor: 1.2998,
    heightFactor: 1.0179,
    left: -0.1456,
    top: -0.0149,
    key: 'onboarding.grooming',
  ),
  _Slide(
    image: AppAssets.onboarding3,
    imageHeight: 284,
    gapAboveContent: 24,
    widthFactor: 1.1532,
    heightFactor: 1.0644,
    left: -0.0795,
    top: -0.027,
    key: 'onboarding.home',
  ),
];

/// How far the white panel reaches above the dots (the photos' ledge sits on
/// it).
const _panelOverlap = 66.0;

/// Logo offset below the status bar, and its size.
const _logoTop = 39.0;
const _logoWidth = 182.0;
const _logoHeight = 81.63;

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _slides.length) return;
    _controller.animateToPage(
      index,
      duration: AppMotion.slow,
      curve: AppMotion.enter,
    );
  }

  Future<void> _finish() async {
    await HelperAuth.setOnboardingSeen();
    // Straight into the app as a guest; Login opens when an account is needed.
    toRemoveAll(const MainShell());
  }

  /// Swiping the text panel turns the page too, like swiping the photo.
  void _onPanelSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl ? velocity > 0 : velocity < 0;
    _goTo(_index + (forward ? 1 : -1));
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 549.h,
            child: Opacity(
              opacity: 0.15,
              child: Image.asset(
                AppAssets.onboardingPattern,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder:
                      (context, i) => _SlidePhoto(
                        slide: _slides[i],
                        // The photo stays below the logo.
                        topLimit: topInset + (_logoTop + _logoHeight + 16).h,
                      ),
                ),
              ),
              GestureDetector(
                onHorizontalDragEnd: _onPanelSwipe,
                child: ColoredBox(
                  color: AppColors.white,
                  child: ContentWidth(child: _panel()),
                ),
              ),
            ],
          ),
          Positioned(
            top: topInset + _logoTop.h,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.logoWhite,
                  width: _logoWidth.w,
                  height: _logoHeight.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel() {
    // The design's 46px under "Skip", but never under the system bar.
    final bottom = math.max(46.h, MediaQuery.paddingOf(context).bottom + 12);
    return Padding(
      padding: EdgeInsets.fromLTRB(26.w, 0, 26.w, bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dots(index: _index),
          SizedBox(height: 16.h),
          // Every slide's texts are laid out so the panel keeps the height
          // of the longest one; only the current one is visible.
          Stack(
            alignment: Alignment.topCenter,
            children: [
              for (var i = 0; i < _slides.length; i++)
                AnimatedOpacity(
                  opacity: i == _index ? 1 : 0,
                  duration: AppMotion.medium,
                  child: _SlideTexts(slide: _slides[i]),
                ),
            ],
          ),
          SizedBox(height: 24.h),
          PrimaryButton(
            label:
                (_isLast ? 'onboarding.get_started' : 'onboarding.next').tr(),
            onTap: _isLast ? _finish : () => _goTo(_index + 1),
          ),
          SizedBox(height: 16.h),
          Pressable(
            onTap: _index == 0 ? _finish : () => _goTo(_index - 1),
            child: Text(
              (_index == 0 ? 'onboarding.skip' : 'onboarding.previous').tr(),
              style: AppTextStyles.roboto(
                16,
                weight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The photo standing on the white panel's ledge. It's as large as in the
/// design when there's room, and shrinks (keeping its proportions) on short
/// screens so it never reaches [topLimit].
class _SlidePhoto extends StatelessWidget {
  final _Slide slide;
  final double topLimit;

  const _SlidePhoto({required this.slide, required this.topLimit});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = slide.gapAboveContent.h;
        final room = constraints.maxHeight - gap - topLimit;
        final height = (slide.imageHeight.w).clamp(0.0, room.clamp(0.0, 1e9));
        // The design frame's proportions (393 wide).
        final width = height * Responsive.designWidth / slide.imageHeight;
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _panelOverlap.h,
              child: const ColoredBox(color: AppColors.white),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: gap,
              child: Center(
                child: CroppedImage(
                  asset: slide.image,
                  width: width,
                  height: height,
                  widthFactor: slide.widthFactor,
                  heightFactor: slide.heightFactor,
                  left: slide.left,
                  top: slide.top,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SlideTexts extends StatelessWidget {
  final _Slide slide;

  const _SlideTexts({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // One line as in the design, shrinking on narrow screens.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${slide.key}.title'.tr(),
            maxLines: 1,
            style: AppTextStyles.nunito(35, weight: FontWeight.w800),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          '${slide.key}.subtitle'.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.nunito(20, weight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Page indicator: the current slide's dot in the brand color.
class _Dots extends StatelessWidget {
  final int index;

  const _Dots({required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _slides.length; i++) ...[
          if (i > 0) SizedBox(width: 4.w),
          AnimatedContainer(
            duration: AppMotion.medium,
            width: 11.w,
            height: 11.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == index ? AppColors.primary : AppColors.grey300,
            ),
          ),
        ],
      ],
    );
  }
}
