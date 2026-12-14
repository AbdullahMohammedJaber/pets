import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/provider/provider_profile_page.dart';
import 'package:pets/view/search/search_page.dart';

/// A clinic as a large card (the website's clinic item): cover photo, name,
/// working hours, rating and "View Profile". Opens the clinic's profile.
class ClinicCard extends StatelessWidget {
  final ProviderModel clinic;

  const ClinicCard({super.key, required this.clinic});

  static const double _radius = 21;

  void _open(BuildContext context) =>
      To(context, ProviderProfilePage(providerId: clinic.id));

  @override
  Widget build(BuildContext context) {
    final radius = _radius.w;
    return Pressable(
      onTap: () => _open(context),
      pressedScale: 0.98,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.fieldBorder, width: 1.11),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 310 / 183,
              child: AppImage(
                clinic.image,
                radius: BorderRadius.vertical(top: Radius.circular(radius)),
                fallback: const _CoverPlaceholder(),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 16.w, 18.w, 19.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clinic.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.roboto(
                      18,
                      weight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                  if (clinic.workingHours.isNotEmpty) ...[
                    SizedBox(height: 4.w),
                    Row(
                      children: [
                        AppIcon(AppAssets.clock, size: 25),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            clinic.workingHours,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.roboto(
                              14,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 4.w),
                  RatingText(
                    rating: clinic.rating,
                    count: clinic.reviewsCount,
                    size: 14,
                  ),
                  SizedBox(height: 8.w),
                  PrimaryButton.small(
                    label: 'provider.view_profile'.tr(),
                    onTap: () => _open(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown while the cover loads, or when the clinic has no logo.
class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryTint,
      alignment: Alignment.center,
      child: SvgPicture.asset(AppAssets.logo, width: 96.w),
    );
  }
}
