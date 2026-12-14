import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/booking/payment_page.dart';
import 'package:pets/view/bookings/booking_details_page.dart';
import 'package:pets/view/booking/widgets/booking_widgets.dart';
import 'package:pets/view/main/main_shell.dart';

/// Cancels [booking] after confirming, reporting the outcome. Shared by the
/// list and the details page; resolves to true when it was canceled.
Future<bool> cancelBooking(BuildContext context, BookingModel booking) async {
  final ok = await showConfirmDialog(
    context,
    title: 'bookings.cancel_title'.tr(),
    message: 'bookings.cancel_message'.tr(),
    confirmLabel: 'bookings.cancel'.tr(),
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  showBoatToast();
  final result = await context.read<BookingsCubit>().cancel(booking);
  closeAllLoading();
  showMessage(
    result.isSuccess ? 'bookings.canceled'.tr() : failureMessage(result),
    value: result.isSuccess,
  );
  return result.isSuccess;
}

/// The Bookings tab.
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadOnOpen(
      onOpen: (context) => context.read<BookingsCubit>().load(),
      child: PageScaffold(
        showBack: false,
        scrollable: false,
        body: BlocBuilder<BookingsCubit, DataState<List<BookingModel>>>(
          builder: (context, state) {
            final bookings = state.data;
            if (bookings == null) {
              return state.isFailure
                  ? ErrorView(
                    message: state.message,
                    onRetry: context.read<BookingsCubit>().load,
                    statusCode: state.statusCode,
                    loginMessage: 'guest.required.bookings'.tr(),
                  )
                  : const LoadingView();
            }
            if (bookings.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 21.w),
                  child: ContentWidth(
                    child: EmptyView(
                      image: AppAssets.bookingsEmpty,
                      title: 'bookings.empty'.tr(),
                      actionLabel: 'bookings.add_first'.tr(),
                      onAction: () => MainTabs.current.value = MainTab.home,
                    ),
                  ),
                ),
              );
            }
            return _BookingsTabs(bookings: bookings);
          },
        ),
      ),
    );
  }
}

/// Which bookings a tab of [BookingsPage] lists.
enum _BookingsTab {
  all,
  pending,
  upcoming,
  completed,
  canceled;

  String get labelKey =>
      this == _BookingsTab.all ? 'bookings.tabs.all' : 'bookings.status.$name';

  bool includes(BookingModel b) => switch (this) {
    _BookingsTab.all => true,
    _BookingsTab.pending => b.status == BookingStatus.pending,
    _BookingsTab.upcoming => b.status == BookingStatus.upcoming,
    _BookingsTab.completed => b.status == BookingStatus.completed,
    _BookingsTab.canceled => b.status == BookingStatus.canceled,
  };
}

// Heights of the collapsing header: the title on top of the pinned tab bar.
double get _titleHeight => 62.h;
double get _tabBarHeight => 48.w;
double get _headerMinHeight => _tabBarHeight + 20.h;
double get _headerMaxHeight => _headerMinHeight + _titleHeight;

/// A collapsing title over a pinned, swipeable status tab bar; each tab
/// lists its bookings.
class _BookingsTabs extends StatelessWidget {
  final List<BookingModel> bookings;

  const _BookingsTabs({required this.bookings});

  @override
  Widget build(BuildContext context) {
    const tabs = _BookingsTab.values;
    final lists = [
      for (final tab in tabs) bookings.where(tab.includes).toList(),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: NestedScrollView(
        headerSliverBuilder:
            (context, _) => [
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _BookingsHeader(
                    total: bookings.length,
                    labels: [for (final tab in tabs) tab.labelKey.tr()],
                    counts: [for (final list in lists) list.length],
                  ),
                ),
              ),
            ],
        body: TabBarView(
          children: [
            for (var i = 0; i < tabs.length; i++)
              _BookingsTabList(tab: tabs[i], bookings: lists[i]),
          ],
        ),
      ),
    );
  }
}

/// The title fades, slides up and shrinks away as the list scrolls, while a
/// frosted backdrop fades in behind the tab bar pinned at the top.
class _BookingsHeader extends SliverPersistentHeaderDelegate {
  final int total;
  final List<String> labels;
  final List<int> counts;

  _BookingsHeader({
    required this.total,
    required this.labels,
    required this.counts,
  });

  @override
  double get minExtent => _headerMinHeight;

  @override
  double get maxExtent => _headerMaxHeight;

  @override
  bool shouldRebuild(_BookingsHeader old) =>
      old.total != total ||
      !listEquals(old.labels, labels) ||
      !listEquals(old.counts, counts);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final range = maxExtent - minExtent;
    final t = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final reveal = Curves.easeOut.transform(1 - t);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16 * t, sigmaY: 16 * t),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.85 * t),
            border: Border(
              bottom: BorderSide(
                color: AppColors.grey200.withValues(alpha: 0.6 * t),
                width: 0.6,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Responsive.maxContentWidth,
                ),
                child: Stack(
                  children: [
                    if (reveal > 0)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: _titleHeight,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: reveal,
                            child: Transform.translate(
                              offset: Offset(0, -18 * t),
                              child: Transform.scale(
                                scale: 0.92 + 0.08 * reveal,
                                alignment: AlignmentDirectional.centerStart,
                                child: _title(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 10.h,
                      height: _tabBarHeight,
                      child: _tabBar(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title() {
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'bookings.title'.tr(),
                style: AppTextStyles.roboto(
                  24,
                  weight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'bookings.total'.tr(args: ['$total']),
                style: AppTextStyles.roboto(13, color: AppColors.grey500),
              ),
            ],
          ),
        ),
        Container(
          width: 44.w,
          height: 44.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.fieldBorder),
          ),
          child: AppIcon(AppAssets.calendarStats, size: 22),
        ),
      ],
    );
  }

  Widget _tabBar() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.fieldBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202C4B),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.zero,
          labelPadding: EdgeInsets.symmetric(horizontal: 14.w),
          dividerColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF0BC3DE)],
            ),
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.grey700,
          labelStyle: AppTextStyles.roboto(13, weight: FontWeight.w600),
          unselectedLabelStyle: AppTextStyles.roboto(
            13,
            weight: FontWeight.w500,
          ),
          tabs: [
            for (var i = 0; i < labels.length; i++)
              Tab(
                height: _tabBarHeight - 8.w,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(labels[i]),
                    SizedBox(width: 6.w),
                    _CountBadge(count: counts[i]),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A tab's count. Takes the tab's (animated) label color, so it turns white
/// with the selected tab as the indicator slides; pops when it changes.
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? AppColors.grey700;
    return AnimatedSwitcher(
      duration: AppMotion.medium,
      switchInCurve: AppMotion.emphasized,
      transitionBuilder:
          (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
      child: Container(
        key: ValueKey(count),
        height: 20.w,
        constraints: BoxConstraints(minWidth: 20.w),
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          '$count',
          style: AppTextStyles.roboto(
            11,
            weight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// One tab's bookings, under the header's overlap. Cards cascade in each
/// time the tab is shown.
class _BookingsTabList extends StatelessWidget {
  final _BookingsTab tab;
  final List<BookingModel> bookings;

  const _BookingsTabList({required this.tab, required this.bookings});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      edgeOffset: _headerMinHeight,
      onRefresh: context.read<BookingsCubit>().load,
      child: CustomScrollView(
        key: PageStorageKey<String>(tab.name),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
          if (bookings.isEmpty)
            const SliverFillRemaining(hasScrollBody: false, child: _EmptyTab())
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(25.w, 8.h, 25.w, 24.h),
              sliver: SliverList.separated(
                itemCount: bookings.length,
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemBuilder:
                    (context, i) => ContentWidth(
                      child: FadeSlideIn.staggered(
                        key: ValueKey(bookings[i].id),
                        index: i,
                        offsetY: 22,
                        beginScale: 0.97,
                        child: _BookingCard(booking: bookings[i]),
                      ),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A tab with no bookings of its status.
class _EmptyTab extends StatelessWidget {
  const _EmptyTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
      child: FadeSlideIn(
        offsetY: 16,
        beginScale: 0.92,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76.w,
              height: 76.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.iconCircle,
                shape: BoxShape.circle,
              ),
              child: AppIcon(AppAssets.calendarStats, size: 32),
            ),
            SizedBox(height: 16.h),
            Text(
              'bookings.empty_tab'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.roboto(15, color: AppColors.grey500),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;

  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(10.w);
    final canCancel = booking.isUpcoming;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.fieldBorder, width: 1.06),
            borderRadius: BorderRadius.vertical(top: radius),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 34.w,
                    height: 34.w,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.iconCircle,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(AppAssets.calendarStats, size: 18),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      formatAppointment(context, booking.appointment),
                      style: AppTextStyles.roboto(14, color: AppColors.primary),
                    ),
                  ),
                  BookingStatusBadge(status: booking.status),
                ],
              ),
              SizedBox(height: 10.w),
              _Row('booking.rows.clinic'.tr(), booking.clinicName),
              SizedBox(height: 10.w),
              _Row('booking.rows.pet'.tr(), booking.petName),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: radius),
          child: Row(
            children: [
              Expanded(
                child: _CardAction(
                  label: 'bookings.view_details'.tr(),
                  color: AppColors.primary,
                  onTap:
                      () => To(context, BookingDetailsPage(booking: booking)),
                ),
              ),
              if (booking.needsPayment)
                Expanded(
                  child: _CardAction(
                    label: 'bookings.pay'.tr(),
                    color: AppColors.success,
                    onTap: () => payBooking(context, booking.id),
                  ),
                ),
              if (canCancel)
                Expanded(
                  child: _CardAction(
                    label: 'bookings.cancel'.tr(),
                    color: AppColors.danger,
                    onTap: () => cancelBooking(context, booking),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.roboto(14, weight: FontWeight.w500)),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.roboto(14, color: AppColors.statValue),
          ),
        ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CardAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 45.w,
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.roboto(
                14,
                weight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
