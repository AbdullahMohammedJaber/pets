import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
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
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/booking/payment_page.dart';
import 'package:pets/view/booking/widgets/booking_widgets.dart';
import 'package:pets/view/main/main_shell.dart';

/// Reviews the booking, picks the payment method and confirms it: books it
/// (`POST customer/bookings`), then pays it in the gateway's web view
/// (`Payments/initiate/{id}`) and lands on My Bookings.
class BookingSummaryPage extends StatefulWidget {
  final BookingRequest request;

  const BookingSummaryPage({super.key, required this.request});

  @override
  State<BookingSummaryPage> createState() => _BookingSummaryPageState();
}

class _BookingSummaryPageState extends State<BookingSummaryPage> {
  PaymentMethod _payment = PaymentMethod.card;
  bool _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    final bookings = context.read<BookingsCubit>();
    final result = await bookings.book(widget.request.withPayment(_payment));
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() => _busy = false);
      showMessage(failureMessage(result), value: false);
      return;
    }
    final id = result.data;
    if (id == null) {
      // Booked, but the response has no id to pay with: it waits in My
      // Bookings with its "Pay" button.
      showMessage('booking.booked'.tr(), value: true);
      toRemoveAll(const MainShell(initialTab: MainTab.bookings));
      return;
    }
    await payBooking(context, id, showLoader: false, leaveOnFailure: true);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return PageScaffold(
      title: 'booking.summary_title'.tr(),
      body: StaggeredColumn(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        offsetY: 16,
        children: [
          InfoRowsCard(
            rows: [
              ('booking.rows.clinic'.tr(), r.provider.name),
              ('booking.rows.pet'.tr(), r.pet.name),
              ('booking.rows.branch'.tr(), r.branch.name),
              ('booking.rows.service'.tr(), r.service.name),
              ('booking.rows.specialist'.tr(), r.specialist.name),
              (
                'booking.rows.appointment'.tr(),
                formatAppointment(context, r.appointment),
              ),
              ('booking.rows.total'.tr(), formatPrice(r.service.price)),
            ],
          ),
          SizedBox(height: 12.h),
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'booking.payment_title'.tr(),
                  style: AppTextStyles.roboto(14),
                ),
                SizedBox(height: 10.w),
                Row(
                  children: [
                    for (final method in PaymentMethod.values) ...[
                      if (method != PaymentMethod.values.first)
                        SizedBox(width: 5.5.w),
                      Expanded(
                        child: _PaymentOption(
                          method: method,
                          selected: method == _payment,
                          onTap: () => setState(() => _payment = method),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          PrimaryButton(
            label: 'booking.confirm_payment'.tr(),
            loading: _busy,
            onTap: _confirm,
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget logo(String asset) => Container(
      height: 20.w,
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      color: AppColors.white,
      child: Image.asset(asset, fit: BoxFit.contain),
    );
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        height: 34.85.w,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFE6E8EB),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0x990173CC),
            width: 0.62,
          ),
          borderRadius: BorderRadius.circular(6.22.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: switch (method) {
            PaymentMethod.card => [
              logo(AppAssets.visa),
              SizedBox(width: 4.w),
              logo(AppAssets.mastercard),
            ],
            PaymentMethod.paypal => [logo(AppAssets.paypal)],
            PaymentMethod.knet => [logo(AppAssets.knet)],
          },
        ),
      ),
    );
  }
}
