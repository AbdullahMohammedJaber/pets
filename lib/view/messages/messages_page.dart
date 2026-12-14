import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/chat/chat_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_search_bar.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/messages/chat_page.dart';

/// "14:00 PM"-style time for today, the date otherwise.
String formatShortTime(BuildContext context, DateTime at) {
  final locale = context.locale.languageCode;
  final now = DateTime.now();
  final today =
      at.year == now.year && at.month == now.month && at.day == now.day;
  return today
      ? DateFormat.jm(locale).format(at)
      : DateFormat.MMMd(locale).format(at);
}

/// The Messages tab: searchable list of conversations.
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConversationsCubit()..load(),
      child: const _MessagesView(),
    );
  }
}

class _MessagesView extends StatefulWidget {
  const _MessagesView();

  @override
  State<_MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends State<_MessagesView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      showBack: false,
      scrollable: false,
      body: BlocBuilder<ConversationsCubit, DataState<List<ConversationModel>>>(
        builder: (context, state) {
          final all = state.data;
          if (all == null) {
            return state.isFailure
                ? ErrorView(
                  message: state.message,
                  onRetry: context.read<ConversationsCubit>().load,
                  statusCode: state.statusCode,
                  loginMessage: 'guest.required.messages'.tr(),
                )
                : const LoadingView();
          }
          if (all.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 25.w),
                child: EmptyView(
                  image: AppAssets.messagesEmpty,
                  title: 'messages.empty'.tr(),
                ),
              ),
            );
          }
          final q = _query.toLowerCase();
          final list = [
            for (final c in all)
              if (q.isEmpty ||
                  c.name.toLowerCase().contains(q) ||
                  c.lastMessage.toLowerCase().contains(q))
                c,
          ];
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: context.read<ConversationsCubit>().load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(25.w, 0, 25.w, 24.h),
              children: [
                ContentWidth(
                  child: AppSearchBar(
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                SizedBox(height: 16.h),
                for (var i = 0; i < list.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: ContentWidth(
                      child: FadeSlideIn.staggered(
                        index: i,
                        offsetY: 16,
                        child: _ConversationTile(conversation: list[i]),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationModel conversation;

  const _ConversationTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.5.w),
      onTap: () {
        context.read<ConversationsCubit>().markRead(c.id);
        To(context, ChatPage.conversation(c));
      },
      child: Row(
        children: [
          // A fixed circle, whatever the image (or the fallback) is.
          ClipOval(
            child: SizedBox.square(
              dimension: 56.w,
              child: AppImage(
                c.avatar,
                width: 56.w,
                height: 56.w,
                // No avatar (`otherUserAvatar: null`) or it failed: the logo.
                fallback: Container(
                  color: AppColors.primaryTint,
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(10.w),
                  child: SvgPicture.asset(AppAssets.logo, fit: BoxFit.contain),
                ),
              ),
            ),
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
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.roboto(
                          14,
                          weight: FontWeight.w500,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      formatShortTime(context, c.lastMessageAt),
                      style: AppTextStyles.roboto(
                        10,
                        color: AppColors.statValue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.w),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.roboto(
                          12,
                          color: AppColors.statValue,
                        ),
                      ),
                    ),
                    if (c.unreadCount > 0) ...[
                      SizedBox(width: 4.w),
                      Container(
                        constraints: BoxConstraints(minWidth: 16.88.w),
                        height: 16.88.w,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(70),
                        ),
                        child: Text(
                          '${c.unreadCount}',
                          style: AppTextStyles.inter(
                            10,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
