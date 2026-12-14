import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/booking/payment_page.dart';
import 'package:pets/view/booking/widgets/booking_widgets.dart';
import 'package:pets/view/bookings/bookings_page.dart';
import 'package:pets/view/bookings/reschedule_page.dart';

/// A booking's details; upcoming ones can be rescheduled or canceled here.
/// Follows [BookingsCubit], so the actions go once it's canceled; the
/// details are fetched again when the page opens.
class BookingDetailsPage extends StatefulWidget {
  final BookingModel booking;

  const BookingDetailsPage({super.key, required this.booking});

  @override
  State<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookingsCubit>().refresh(widget.booking.id);
  }

  void _reschedule(BookingModel b) {
    if (!b.canLookUpTimes) {
      showMessage('bookings.reschedule_unavailable'.tr(), value: false);
      return;
    }
    To(context, ReschedulePage(booking: b));
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    return BlocSelector<
      BookingsCubit,
      DataState<List<BookingModel>>,
      BookingModel
    >(
      selector:
          (state) =>
              state.data?.where((b) => b.id == booking.id).firstOrNull ??
              booking,
      builder: (context, b) {
        return PageScaffold(
          title: 'bookings.details_title'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              InfoRowsCard(
                rows: [
                  ('booking.rows.clinic'.tr(), b.clinicName),
                  ('booking.rows.pet'.tr(), b.petName),
                  ('booking.rows.branch'.tr(), b.branchName),
                  ('booking.rows.service'.tr(), b.serviceName),
                  ('booking.rows.specialist'.tr(), b.specialistName),
                  (
                    'booking.rows.appointment'.tr(),
                    formatAppointment(context, b.appointment),
                  ),
                  (
                    'booking.rows.payment'.tr(),
                    b.paymentMethod?.labelKey.tr() ?? '-',
                  ),
                  ('booking.rows.total'.tr(), formatPrice(b.total)),
                ],
              ),
              if (b.needsPayment) ...[
                SizedBox(height: 25.h),
                PrimaryButton(
                  label: 'bookings.pay'.tr(),
                  onTap: () => payBooking(context, b.id),
                ),
              ],
              if (b.isUpcoming) ...[
                SizedBox(height: b.needsPayment ? 12.h : 25.h),
                Pressable(
                  onTap: () => _reschedule(b),
                  pressedScale: 0.98,
                  child: Container(
                    height: 52.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'bookings.reschedule'.tr(),
                      style: AppTextStyles.roboto(
                        18,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Pressable(
                  onTap: () => cancelBooking(context, b),
                  pressedScale: 0.98,
                  child: Container(
                    height: 52.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'bookings.cancel'.tr(),
                      style: AppTextStyles.roboto(
                        18,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
