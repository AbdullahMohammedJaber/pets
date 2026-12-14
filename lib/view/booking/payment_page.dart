import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Pays [bookingId]: asks the backend for the gateway page, opens it, and
/// once it's closed (callback reached or back pressed) checks the booking
/// and lands on My Bookings. A booking still pending there failed or wasn't
/// paid, and keeps its "Pay" button.
///
/// [showLoader] is false when the caller already shows its own busy state.
/// [leaveOnFailure] still opens My Bookings when the payment can't start
/// (right after booking, so the summary can't book it a second time).
Future<void> payBooking(
  BuildContext context,
  String bookingId, {
  bool showLoader = true,
  bool leaveOnFailure = false,
}) async {
  final bookings = context.read<BookingsCubit>();
  if (showLoader) showBoatToast();
  final result = await bookings.initiatePayment(bookingId);
  if (showLoader) closeAllLoading();
  final url = result.data;
  final failure =
      !result.isSuccess
          ? failureMessage(result)
          : url == null && !useMockBookings
          ? 'booking.payment_unavailable'.tr()
          : null;
  if (failure != null) {
    showMessage(failure, value: false);
    if (leaveOnFailure) {
      toRemoveAll(const MainShell(initialTab: MainTab.bookings));
    }
    return;
  }
  if (url != null && context.mounted) {
    await To(context, PaymentPage(url: url));
  }

  final booking = await bookings.refresh(bookingId);
  if (booking != null) {
    final paid = !booking.needsPayment;
    showMessage(
      paid ? 'booking.payment_done'.tr() : 'booking.payment_failed'.tr(),
      value: paid,
    );
  }
  toRemoveAll(const MainShell(initialTab: MainTab.bookings));
}

/// The payment gateway in a web view. Closes itself once the gateway sends
/// it back to the backend's [ApiService.paymentCallback] (which records the
/// payment), or when the user goes back.
class PaymentPage extends StatefulWidget {
  final String url;

  const PaymentPage({super.key, required this.url});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _closed = false;

  static bool _isCallback(String url) =>
      url.toLowerCase().contains(ApiService.paymentCallback.toLowerCase());

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(AppColors.white)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (_) {
                if (mounted) setState(() => _loading = true);
              },
              // The callback page has to load: it's what records the payment.
              onPageFinished: (url) {
                if (_isCallback(url)) return _close();
                if (mounted) setState(() => _loading = false);
              },
              onWebResourceError: (error) {
                final url = error.url;
                if (error.isForMainFrame == true &&
                    url != null &&
                    _isCallback(url)) {
                  _close();
                }
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'booking.payment_page_title'.tr(),
      scrollable: false,
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
