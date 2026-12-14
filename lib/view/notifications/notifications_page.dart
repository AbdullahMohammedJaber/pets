import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/notifications/notifications_cubits.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/messages/messages_page.dart';

/// The Notifications tab.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit()..load(),
      child: PageScaffold(
        showBack: false,
        scrollable: false,
        body:
            BlocBuilder<NotificationsCubit, DataState<List<NotificationModel>>>(
              builder: (context, state) {
                final list = state.data;
                if (list == null) {
                  return state.isFailure
                      ? ErrorView(
                        message: state.message,
                        onRetry: context.read<NotificationsCubit>().load,
                        statusCode: state.statusCode,
                        loginMessage: 'guest.required.notifications'.tr(),
                      )
                      : const LoadingView();
                }
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'notifications.empty'.tr(),
                      style: AppTextStyles.roboto(14, color: AppColors.grey500),
                    ),
                  );
                }
                final cubit = context.read<NotificationsCubit>();
                final hasMore = cubit.hasMore;
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh:
                      () => Future.wait([
                        cubit.load(),
                        context.read<UnreadNotificationsCubit>().load(),
                      ]),
                  child: NotificationListener<ScrollNotification>(
                    // Fetch the next page shortly before reaching the end.
                    onNotification: (n) {
                      if (n.metrics.extentAfter < 300) cubit.loadMore();
                      return false;
                    },
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(25.w, 0, 25.w, 24.h),
                      itemCount: list.length + (hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => SizedBox(height: 8.h),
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
                            child: _NotificationTile(
                              notification: list[i],
                              onTap: () {
                                if (cubit.markAsRead(list[i])) {
                                  context
                                      .read<UnreadNotificationsCubit>()
                                      .decrement();
                                }
                              },
                            ),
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

/// An unread notification has a bolder title and a dot next to its time.
class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return Pressable(
      onTap: onTap,
      child: AppCard(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 15.w),
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.iconCircle,
                shape: BoxShape.circle,
              ),
              child: AppIcon(AppAssets.bell, color: AppColors.primary),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          n.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.roboto(
                            14,
                            weight:
                                n.isRead ? FontWeight.w500 : FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        formatShortTime(context, n.createdAt),
                        style: AppTextStyles.roboto(
                          10,
                          color: AppColors.statValue,
                        ),
                      ),
                      if (!n.isRead) ...[
                        SizedBox(width: 4.w),
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    n.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.roboto(12, color: AppColors.statValue),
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
