import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/provider/widgets/clinic_card.dart';

/// A Home service category: every clinic offering it (`Home/search` with its
/// `ServiceCategoryId`), loaded a page at a time while scrolling.
class CategoryClinicsPage extends StatelessWidget {
  final ServiceCategory category;

  const CategoryClinicsPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClinicsCubit(SearchFilters(category: category))..load(),
      child: PageScaffold(
        title: category.name,
        scrollable: false,
        body: BlocBuilder<ClinicsCubit, DataState<List<ProviderModel>>>(
          builder: (context, state) {
            final cubit = context.read<ClinicsCubit>();
            final list = state.data;
            if (list == null) {
              return state.isFailure
                  ? ErrorView(message: state.message, onRetry: cubit.load)
                  : const LoadingView();
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: cubit.load,
              child:
                  list.isEmpty
                      ? _Empty()
                      : NotificationListener<ScrollNotification>(
                        // Fetch the next page shortly before reaching the end.
                        onNotification: (n) {
                          if (n.metrics.extentAfter < 400) cubit.loadMore();
                          return false;
                        },
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            25.w,
                            0,
                            25.w,
                            24.h + MediaQuery.paddingOf(context).bottom,
                          ),
                          itemCount: list.length + (cubit.hasMore ? 1 : 0),
                          separatorBuilder: (_, __) => SizedBox(height: 16.h),
                          itemBuilder: (context, i) {
                            if (i == list.length) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: const LoadingView(),
                              );
                            }
                            return ContentWidth(
                              child: FadeSlideIn.staggered(
                                index: i,
                                offsetY: 16,
                                child: ClinicCard(clinic: list[i]),
                              ),
                            );
                          },
                        ),
                      ),
            );
          },
        ),
      ),
    );
  }
}

/// Scrollable so pull-to-refresh still works on an empty category.
class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder:
          (context, c) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: c.maxHeight,
              child: Center(
                child: Text(
                  'search.no_clinics'.tr(),
                  style: AppTextStyles.roboto(14, color: AppColors.grey500),
                ),
              ),
            ),
          ),
    );
  }
}
