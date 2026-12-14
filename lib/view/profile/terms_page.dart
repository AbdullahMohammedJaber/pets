import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/profile/profile_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';

/// App version shown under the terms.
const appVersion = '1.0.0';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TermsCubit()..load(),
      child: BlocBuilder<TermsCubit, DataState<String>>(
        builder: (context, state) {
          final terms = state.data;
          return PageScaffold(
            title: 'terms.title'.tr(),
            body:
                terms == null
                    ? (state.isFailure
                        ? ErrorView(
                          message: state.message,
                          onRetry: context.read<TermsCubit>().load,
                        )
                        : const LoadingView())
                    : FadeSlideIn(
                      offsetY: 12,
                      child: Column(
                        children: [
                          Text(
                            terms,
                            style: AppTextStyles.roboto(14, lineHeight: 16.41),
                          ),
                          SizedBox(height: 32.h),
                          Text(
                            '${'terms.version'.tr()} $appVersion',
                            style: AppTextStyles.roboto(
                              16,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
          );
        },
      ),
    );
  }
}
