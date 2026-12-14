import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/booking/widgets/booking_widgets.dart';

/// Moves an upcoming [booking] to another free time of the same branch,
/// service and specialist.
class ReschedulePage extends StatelessWidget {
  final BookingModel booking;

  const ReschedulePage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AvailableTimesCubit()),
        BlocProvider(create: (_) => ActionCubit()),
      ],
      child: _RescheduleView(booking: booking),
    );
  }
}

class _RescheduleView extends StatefulWidget {
  final BookingModel booking;

  const _RescheduleView({required this.booking});

  @override
  State<_RescheduleView> createState() => _RescheduleViewState();
}

class _RescheduleViewState extends State<_RescheduleView> {
  late DateTime _day = _initialDay;
  TimeSlot? _time;

  /// The booking's own day if still ahead, else today.
  DateTime get _initialDay {
    final at = widget.booking.appointment;
    final day = DateTime(at.year, at.month, at.day);
    return day.isBefore(today) ? today : day;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final b = widget.booking;
    context.read<AvailableTimesCubit>().loadFor(
      AvailableTimesQuery(
        branchId: b.branchId!,
        serviceId: b.serviceId!,
        teamMemberId: b.teamMemberId!,
        day: _day,
      ),
    );
  }

  void _selectDay(DateTime day) {
    setState(() {
      _day = day;
      _time = null;
    });
    _load();
  }

  void _save() {
    if (_time == null) {
      showMessage('booking.validation.time'.tr(), value: false);
      return;
    }
    final bookings = context.read<BookingsCubit>();
    final at = atSlot(_day, _time!);
    context.read<ActionCubit>().run(
      () => bookings.reschedule(widget.booking, at),
    );
  }

  @override
  Widget build(BuildContext context) {
    final times = context.watch<AvailableTimesCubit>().state;
    return BlocConsumer<ActionCubit, ActionState>(
      listener: (context, state) {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('bookings.rescheduled'.tr(), value: true);
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final b = widget.booking;
        return PageScaffold(
          title: 'bookings.reschedule_title'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              InfoRowsCard(
                highlightLast: false,
                rows: [
                  ('booking.rows.clinic'.tr(), b.clinicName),
                  ('booking.rows.service'.tr(), b.serviceName),
                  ('booking.rows.specialist'.tr(), b.specialistName),
                  (
                    'booking.rows.appointment'.tr(),
                    formatAppointment(context, b.appointment),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              FieldLabel('booking.date_time'.tr()),
              SizedBox(height: 8.h),
              DayStrip(first: today, selected: _day, onSelect: _selectDay),
              SizedBox(height: 8.h),
              TimeSlots(
                day: _day,
                state: times,
                selected: _time,
                onSelect: (t) => setState(() => _time = t),
                onRetry: context.read<AvailableTimesCubit>().load,
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: 'bookings.reschedule_save'.tr(),
                loading: state.isLoading,
                onTap: _save,
              ),
            ],
          ),
        );
      },
    );
  }
}
