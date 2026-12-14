import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/auth/end_session.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/managment/profile/profile_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/view/pets/my_pets_page.dart';
import 'package:pets/view/profile/addresses_page.dart';
import 'package:pets/view/profile/complaints_page.dart';
import 'package:pets/view/profile/delete_account_page.dart';
import 'package:pets/view/profile/edit_profile_page.dart';
import 'package:pets/view/profile/terms_page.dart';

/// The Profile tab: the user card on the header photo and the menu.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'profile.logout_title'.tr(),
      message: 'profile.logout_message'.tr(),
      confirmLabel: 'profile.logout'.tr(),
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await endSession(context);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final items = [
      (
        AppAssets.paw,
        'profile.menu.pets',
        () => To(context, const MyPetsPage()),
      ),
      (
        AppAssets.mapPin,
        'profile.menu.addresses',
        () => To(context, const AddressesPage()),
      ),
      (
        AppAssets.messageQuestion,
        'profile.menu.complaints',
        () => To(context, const ComplaintsPage()),
      ),
      (
        AppAssets.question,
        'profile.menu.terms',
        () => To(context, const TermsPage()),
      ),
    ];

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 220.h + topInset,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(AppAssets.homeHeader, fit: BoxFit.cover),
              const ColoredBox(color: Color(0x33000000)),
              Opacity(
                opacity: 0.05,
                child: Image.asset(
                  AppAssets.onboardingPattern,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
        ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(height: topInset + 9.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w),
              child: ContentWidth(
                child: LoadOnOpen(
                  onOpen: (context) {
                    context.read<ProfileCubit>().load();
                    context.read<PetsCubit>().load();
                  },
                  child: const _UserCard(),
                ),
              ),
            ),
            SizedBox(height: 27.h),
            Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.sizeOf(context).height - topInset - 220.h,
              ),
              padding: EdgeInsets.fromLTRB(25.w, 30.h, 25.w, 24.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
              ),
              child: ContentWidth(
                child: StaggeredColumn(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  offsetY: 16,
                  children: [
                    AppCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.w,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.w),
                                child: const Divider(
                                  height: 1,
                                  color: Color(0xFFE6E8EB),
                                ),
                              ),
                            _MenuRow(
                              icon: items[i].$1,
                              label: items[i].$2.tr(),
                              onTap: items[i].$3,
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    AppCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.w,
                      ),
                      child: _MenuRow(
                        icon: AppAssets.logout,
                        label: 'profile.logout'.tr(),
                        onTap: () => _logout(context),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    const _DeleteAccountRow(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Avatar, name, pets count and "Edit Profile" on a frosted card.
class _UserCard extends StatelessWidget {
  const _UserCard();

  @override
  Widget build(BuildContext context) {
    final pets = context.select<PetsCubit, int>((c) => c.state.pets.length);
    return BlocBuilder<ProfileCubit, DataState<UserProfile>>(
      builder: (context, state) {
        final user = state.data;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.w),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(15.w),
          ),
          child: Row(
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1.6),
                ),
                child: ClipOval(
                  child: AppImage(
                    user?.avatar,
                    fallback: Container(
                      color: AppColors.iconCircle,
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppAssets.navProfile,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.roboto(
                        18,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      'profile.pets_count'.plural(pets),
                      style: AppTextStyles.roboto(
                        12,
                        color: const Color(0xFFE6E8EB),
                      ),
                    ),
                  ],
                ),
              ),
              Pressable(
                onTap: () => To(context, const EditProfilePage()),
                child: Container(
                  height: 32.w,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(AppAssets.edit, size: 16),
                      SizedBox(width: 4.w),
                      Text(
                        'profile.edit'.tr(),
                        style: AppTextStyles.roboto(
                          12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Low-key red entry under Logout, so it's findable (App Store requires it)
/// without competing with the main menu.
class _DeleteAccountRow extends StatelessWidget {
  const _DeleteAccountRow();

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => To(context, const DeleteAccountPage()),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline_rounded,
              size: 18.w,
              color: AppColors.danger,
            ),
            SizedBox(width: 6.w),
            Text(
              'profile.delete_account.title'.tr(),
              style: AppTextStyles.roboto(
                14,
                weight: FontWeight.w500,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Row(
        children: [
          AppIcon(icon),
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.roboto(14, color: AppColors.secondary),
            ),
          ),
          const AppChevron(),
        ],
      ),
    );
  }
}
