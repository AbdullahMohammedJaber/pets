import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';

/// "Sep 23 / 10:30 AM" in the app's language.
String formatAppointment(BuildContext context, DateTime at) {
  final locale = context.locale.languageCode;
  return '${DateFormat.MMMd(locale).format(at)} / ${DateFormat.jm(locale).format(at)}';
}

String formatPrice(double price) =>
    '\$${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}';

/// A white card of "Label ········ value" rows (booking summary/details).
/// The last row is highlighted when [highlightLast] (the total).
class InfoRowsCard extends StatelessWidget {
  final List<(String, String)> rows;
  final bool highlightLast;

  const InfoRowsCard({
    super.key,
    required this.rows,
    this.highlightLast = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 10.w),
              child: Row(
                children: [
                  Text(
                    rows[i].$1,
                    style: AppTextStyles.roboto(14, weight: FontWeight.w600),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          highlightLast && i == rows.length - 1
                              ? AppTextStyles.roboto(
                                14,
                                weight: FontWeight.w600,
                                color: AppColors.primary,
                              )
                              : AppTextStyles.roboto(
                                14,
                                color: AppColors.statValue,
                              ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// How many days ahead can be booked.
const bookableDays = 30;

/// Today at midnight.
DateTime get today {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// [day] at [slot] ("HH:mm").
DateTime atSlot(DateTime day, TimeSlot slot) {
  final parts = slot.split(':');
  return DateTime(
    day.year,
    day.month,
    day.day,
    int.parse(parts[0]),
    int.parse(parts[1]),
  );
}

/// The month label with ‹ › and the scrolling strip of days.
class DayStrip extends StatefulWidget {
  final DateTime first;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  const DayStrip({
    super.key,
    required this.first,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  final _scroll = ScrollController();
  int _firstVisible = 0;

  double get _step => 56.w + 4.w;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final i = (_scroll.offset / _step).round();
      if (i != _firstVisible) setState(() => _firstVisible = i);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _page(int direction) {
    final target = (_scroll.offset + direction * _step * 5).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration: AppMotion.medium,
      curve: AppMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    final visibleDay = widget.first.add(Duration(days: _firstVisible));
    final rtl = Directionality.of(context) == ui.TextDirection.rtl;
    Widget arrow(int direction) => Pressable(
      onTap: () => _page(direction),
      child: RotatedBox(
        quarterTurns: (direction > 0) != rtl ? 3 : 1,
        child: AppIcon(AppAssets.chevronDown, size: 18, color: AppColors.black),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppIcon(AppAssets.calendarEvent, color: AppColors.primary),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(visibleDay),
                style: AppTextStyles.roboto(14, color: AppColors.secondary),
              ),
            ),
            arrow(-1),
            arrow(1),
          ],
        ),
        SizedBox(height: 8.h),
        SizedBox(
          height: 69.w,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: bookableDays,
            separatorBuilder: (_, __) => SizedBox(width: 4.w),
            itemBuilder: (context, i) {
              final day = widget.first.add(Duration(days: i));
              final active = day == widget.selected;
              return Pressable(
                onTap: () => widget.onSelect(day),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 56.w,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.white,
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.fieldBorder,
                    ),
                    borderRadius: BorderRadius.circular(5.w),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat.E(locale).format(day),
                        style: AppTextStyles.roboto(
                          12,
                          color: active ? AppColors.white : AppColors.statValue,
                        ),
                      ),
                      SizedBox(height: 4.w),
                      Text(
                        '${day.day}',
                        style: AppTextStyles.roboto(
                          16,
                          weight: FontWeight.w500,
                          color: active ? AppColors.white : AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The free start times of [day] from `available-times` (past ones are
/// dropped today), with loading / retry / empty states; an empty day shows
/// the server's reason when it gives one. [hint] shows
/// instead while the picks it needs are missing.
class TimeSlots extends StatelessWidget {
  final DateTime day;
  final DataState<List<TimeSlot>> state;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelect;
  final VoidCallback onRetry;
  final String? hint;

  const TimeSlots({
    super.key,
    required this.day,
    required this.state,
    required this.selected,
    required this.onSelect,
    required this.onRetry,
    this.hint,
  });

  /// [slots] without the ones already past when [day] is today.
  static List<TimeSlot> upcoming(DateTime day, List<TimeSlot> slots) {
    final now = DateTime.now();
    return [
      for (final slot in slots)
        if (atSlot(day, slot).isAfter(now)) slot,
    ];
  }

  @override
  Widget build(BuildContext context) {
    Widget note(String text, {VoidCallback? onTap}) => Pressable(
      onTap: onTap,
      child: Text(
        text,
        style: AppTextStyles.roboto(
          12,
          color: onTap == null ? AppColors.grey500 : AppColors.error,
        ),
      ),
    );

    if (hint != null) return note(hint!);
    final data = state.data;
    if (data == null) {
      if (state.isFailure) {
        return note(
          '${state.message}\n${'booking.slots_retry'.tr()}',
          onTap: onRetry,
        );
      }
      return SizedBox(
        height: 46.w,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    final slots = upcoming(day, data);
    if (slots.isEmpty) {
      // The server says why the day is empty (closed, fully booked...); past
      // times dropped today have no such note.
      return note(
        data.isEmpty && state.message.isNotEmpty
            ? state.message
            : 'booking.no_slots'.tr(),
      );
    }
    final locale = context.locale.languageCode;
    return SizedBox(
      height: 46.w,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: slots.length,
        separatorBuilder: (_, __) => SizedBox(width: 4.w),
        itemBuilder: (context, i) {
          final slot = slots[i];
          final active = slot == selected;
          return Pressable(
            onTap: () => onSelect(slot),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              width: 84.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.primaryTint : AppColors.white,
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.fieldBorder,
                ),
                borderRadius: BorderRadius.circular(5.w),
              ),
              child: Text(
                DateFormat.jm(locale).format(atSlot(day, slot)),
                style: AppTextStyles.roboto(
                  12,
                  color: active ? AppColors.primary : AppColors.statValue,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Awaiting payment / Coming / Completed / Canceled pill.
class BookingStatusBadge extends StatelessWidget {
  final BookingStatus status;

  const BookingStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      BookingStatus.pending => (
        const Color(0xFFEFF1F4),
        const Color(0xFF6B7280),
      ),
      BookingStatus.upcoming => (
        const Color(0xFFFFF2E8),
        const Color(0xFFFD8B2C),
      ),
      BookingStatus.completed => (
        const Color(0xFFE8F7F1),
        const Color(0xFF41B18C),
      ),
      BookingStatus.canceled => (
        const Color(0xFFFDE8E8),
        const Color(0xFFDC2626),
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.labelKey.tr(),
        style: AppTextStyles.roboto(10, color: fg),
      ),
    );
  }
}
