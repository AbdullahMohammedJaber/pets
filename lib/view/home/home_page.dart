import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/managment/notifications/notifications_cubits.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_search_bar.dart';
import 'package:pets/util/widgets/guest_views.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/home/widgets/location_selector.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:pets/view/pets/add_pet_page.dart';
import 'package:pets/view/pets/pet_profile_page.dart';
import 'package:pets/view/pets/widgets/pet_widgets.dart';
import 'package:pets/view/search/category_clinics_page.dart';
import 'package:pets/view/search/filters_page.dart';
import 'package:pets/view/search/search_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadOnOpen(
      onOpen: (context) {
        // A guest has no pets or notifications; services load either way.
        if (HelperAuth.isLoggedIn) {
          context.read<PetsCubit>().load();
          context.read<UnreadNotificationsCubit>().load();
        }
        // Shared with Filters; pull to refresh fetches it again.
        context.read<CategoriesCubit>().ensureLoaded();
      },
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _openFilters(BuildContext context) async {
    final filters = await openFilters(context);
    if (filters != null && context.mounted) {
      To(context, SearchPage(initial: filters));
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await Future.wait([
          context.read<CategoriesCubit>().load(),
          if (HelperAuth.isLoggedIn) ...[
            context.read<PetsCubit>().load(),
            context.read<UnreadNotificationsCubit>().load(),
          ],
        ]);
      },
      child: Stack(
        children: [
          // Header photo, darkened, with the faint pet pattern on top.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 313.h + topInset,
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
                    alignment: Alignment.topCenter,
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
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ContentWidth(
                  child: Row(
                    children: [
                      const Expanded(child: LocationSelector()),
                      _BellButton(
                        onTap:
                            () =>
                                MainTabs.current.value = MainTab.notifications,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              // The white sheet starts behind the pet card's lower part.
              Stack(
                children: [
                  Positioned.fill(
                    top: 113.w,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20.w),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: ContentWidth(child: _content(context)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<PetsCubit, PetsState>(
          builder: (context, state) {
            final selected = state.selected;
            return FadeSlideIn(
              offsetY: 16,
              child: HomePetCard(
                selected: selected,
                others: [
                  for (final p in state.pets)
                    if (p.id != selected?.id) p,
                ],
                onSelect: context.read<PetsCubit>().select,
                onAdd: () async {
                  if (await requireLogin(context) && context.mounted) {
                    To(context, const AddPetPage());
                  }
                },
                onViewProfile:
                    selected == null
                        ? null
                        : () => To(context, PetProfilePage(pet: selected)),
              ),
            );
          },
        ),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: AppSearchBar(
                shadow: true,
                onTap: () => To(context, const SearchPage(autofocus: true)),
              ),
            ),
            SizedBox(width: 4.w),
            FilterButton(onTap: () => _openFilters(context)),
          ],
        ),
        SizedBox(height: 20.h),
        Text(
          'home.services'.tr(),
          style: AppTextStyles.roboto(
            20,
            weight: FontWeight.w600,
            color: AppColors.secondary,
          ),
        ),
        SizedBox(height: 12.h),
        BlocBuilder<CategoriesCubit, DataState<List<ServiceCategory>>>(
          builder: (context, state) {
            final categories = state.data;
            if (categories == null) {
              return state.isFailure
                  ? ErrorView(
                    message: state.message,
                    onRetry: context.read<CategoriesCubit>().load,
                  )
                  : const LoadingView();
            }
            return _CategoryGrid(categories: categories);
          },
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BellButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 52.w,
        height: 52.w,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0x26FFFFFF),
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AppIcon(AppAssets.bell, size: 26, color: AppColors.white),
            PositionedDirectional(
              top: -4.w,
              end: -6.w,
              child: BlocBuilder<UnreadNotificationsCubit, DataState<int>>(
                builder: (context, state) {
                  final count = state.data ?? 0;
                  return AnimatedScale(
                    scale: count > 0 ? 1 : 0,
                    duration: AppMotion.fast,
                    child: _CountBadge(count: count),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red pill with the unread count; "99+" past two digits.
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 16.w, minHeight: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(8.w),
        border: Border.all(color: AppColors.white, width: 1.2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppTextStyles.roboto(
          9,
          weight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
    );
  }
}

/// Service categories, three per row on phones (four on wider screens).
class _CategoryGrid extends StatelessWidget {
  final List<ServiceCategory> categories;

  const _CategoryGrid({required this.categories});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 500 ? 4 : 3;
        final gap = 12.w;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < categories.length; i++)
              FadeSlideIn.staggered(
                index: i,
                offsetY: 16,
                child: SizedBox(
                  width: width,
                  child: _CategoryTile(category: categories[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final ServiceCategory category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.fromLTRB(4.w, 25.w, 4.w, 25.w),
      onTap:
          () => To(context, CategoryClinicsPage(category: category)),
      child: Column(
        children: [
          AppImage(
            category.image,
            width: 88.w,
            height: 88.w,
            fit: BoxFit.contain,
          ),
          SizedBox(
            height: 14.sp * 1.2,
            child: Text(
              category.name,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.roboto(12, color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }
}
