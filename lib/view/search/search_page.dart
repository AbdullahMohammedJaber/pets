import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_search_bar.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/provider/provider_profile_page.dart';
import 'package:pets/view/search/filters_page.dart';

/// Search results ("Serach Results") and category pages: the search bar
/// with the filter button, the active filters as removable chips and the
/// matching providers.
class SearchPage extends StatelessWidget {
  final SearchFilters initial;
  final bool autofocus;

  /// The category's name, when opened from a Home category.
  final String? title;

  const SearchPage({
    super.key,
    this.initial = const SearchFilters(),
    this.autofocus = false,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(initial: initial)..search(),
      child: _SearchView(autofocus: autofocus),
    );
  }
}

class _SearchView extends StatefulWidget {
  final bool autofocus;

  const _SearchView({required this.autofocus});

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final _query = TextEditingController(
    text: context.read<SearchCubit>().state.filters.query,
  );
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => context.read<SearchCubit>().setQuery(value.trim()),
    );
  }

  /// The sheet always opens empty: each filter run starts from scratch and
  /// replaces the previous one. Only the typed search text is kept.
  Future<void> _openFilters() async {
    final cubit = context.read<SearchCubit>();
    final filters = await openFilters(
      context,
      initial: SearchFilters(query: cubit.state.filters.query),
    );
    if (filters != null) cubit.search(filters);
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      showBack: false,
      scrollable: false,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(25.w, 21.h, 25.w, 0),
            child: ContentWidth(
              child: Row(
                children: [
                  const AppBackButton(),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: AppSearchBar(
                      controller: _query,
                      autofocus: widget.autofocus,
                      onChanged: _onQuery,
                      onSubmitted:
                          (v) => context.read<SearchCubit>().setQuery(v.trim()),
                      trailing: Pressable(
                        onTap: _openFilters,
                        child: AppIcon(
                          AppAssets.filter,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                final chips = _chips(context, state.filters);
                final results = state.results;
                final list = results.data;
                return CustomScrollView(
                  slivers: [
                    if (chips.isNotEmpty)
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 32.w + 16.h,
                          child: ListView.separated(
                            padding: EdgeInsets.fromLTRB(25.w, 16.h, 25.w, 0),
                            scrollDirection: Axis.horizontal,
                            itemCount: chips.length,
                            separatorBuilder: (_, __) => SizedBox(width: 4.w),
                            itemBuilder: (_, i) => chips[i],
                          ),
                        ),
                      ),
                    if (list == null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child:
                            results.isFailure
                                ? ErrorView(
                                  message: results.message,
                                  onRetry: context.read<SearchCubit>().search,
                                )
                                : const LoadingView(),
                      )
                    else if (list.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'search.empty'.tr(),
                            style: AppTextStyles.roboto(
                              14,
                              color: AppColors.grey500,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          25.w,
                          24.h,
                          25.w,
                          24.h + MediaQuery.paddingOf(context).bottom,
                        ),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, __) => SizedBox(height: 8.h),
                          itemBuilder:
                              (context, i) => ContentWidth(
                                child: FadeSlideIn.staggered(
                                  index: i,
                                  offsetY: 16,
                                  child: ProviderCard(provider: list[i]),
                                ),
                              ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// One removable chip per active filter.
  List<Widget> _chips(BuildContext context, SearchFilters f) {
    final cubit = context.read<SearchCubit>();
    SearchFilters copy({
      bool sort = true,
      bool category = true,
      bool petType = true,
      bool city = true,
      bool price = true,
      bool rating = true,
      bool date = true,
      bool time = true,
    }) => SearchFilters(
      query: f.query,
      category: category ? f.category : null,
      sortBy: sort ? f.sortBy : null,
      petType: petType ? f.petType : null,
      city: city ? f.city : null,
      minPrice: price ? f.minPrice : null,
      maxPrice: price ? f.maxPrice : null,
      minRating: rating ? f.minRating : null,
      date: date ? f.date : null,
      time: time ? f.time : null,
    );

    final chips = <Widget>[];
    void add(String label, SearchFilters without) => chips.add(
      FilterChipTag(label: label, onRemove: () => cubit.search(without)),
    );

    if (f.sortBy != null) add(f.sortBy!.labelKey.tr(), copy(sort: false));
    if (f.category != null) add(f.category!.name, copy(category: false));
    if (f.petType != null) add(f.petType!.name, copy(petType: false));
    if (f.city != null) {
      add(f.city!.name(context.locale.languageCode), copy(city: false));
    }
    if (f.minPrice != null || f.maxPrice != null) {
      add(
        '${(f.minPrice ?? 0).round()}\$ - ${(f.maxPrice ?? maxFilterPrice).round()}\$',
        copy(price: false),
      );
    }
    if (f.minRating != null) {
      add('+${f.minRating!.toStringAsFixed(1)} ★', copy(rating: false));
    }
    if (f.date != null) {
      add(
        DateFormat.MMMd(context.locale.languageCode).format(f.date!),
        copy(date: false),
      );
    }
    if (f.time != null) add(f.time!.format(context), copy(time: false));
    return chips;
  }
}

/// Brand-colored pill naming an active filter, with an × to drop it.
class FilterChipTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const FilterChipTag({super.key, required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onRemove,
      child: Container(
        height: 32.w,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.roboto(14, color: AppColors.white),
            ),
            SizedBox(width: 4.w),
            AppIcon(AppAssets.close, size: 16, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}

/// A provider in results lists: photo, name, working hours and rating.
class ProviderCard extends StatelessWidget {
  final ProviderModel provider;

  const ProviderCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.w),
      onTap: () => To(context, ProviderProfilePage(providerId: provider.id)),
      child: Row(
        children: [
          AppImage(
            provider.image,
            width: 91.w,
            height: 77.w,
            radius: BorderRadius.circular(10.w),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.roboto(
                    14,
                    weight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
                SizedBox(height: 4.w),
                Row(
                  children: [
                    AppIcon(AppAssets.clock, size: 18),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        provider.workingHours,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.roboto(
                          12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.w),
                RatingText(
                  rating: provider.rating,
                  count: provider.reviewsCount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ☆ 4.5 (129)
class RatingText extends StatelessWidget {
  final double rating;
  final int count;
  final double size;
  final bool filledStar;

  const RatingText({
    super.key,
    required this.rating,
    required this.count,
    this.size = 12,
    this.filledStar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          filledStar ? AppAssets.starFilled : AppAssets.star,
          size: size * 1.5,
        ),
        SizedBox(width: 4.w),
        Text.rich(
          TextSpan(
            text: rating.toStringAsFixed(1),
            style: AppTextStyles.roboto(size, weight: FontWeight.w600),
            children: [
              TextSpan(
                text: ' ($count)',
                style: AppTextStyles.roboto(size, color: AppColors.grey500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
