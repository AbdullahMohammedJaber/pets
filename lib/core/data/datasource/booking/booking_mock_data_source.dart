import 'package:pets/core/data/datasource/booking/booking_data_source.dart';
import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/server/result.dart';

class BookingMockDataSource implements BookingDataSource {
  final _store = MockStore.instance;

  @override
  Future<ApiResult<List<BookingModel>>> getBookings() {
    final list = List.of(_store.bookings)
      ..sort((a, b) => b.appointment.compareTo(a.appointment));
    return MockStore.ok(list);
  }

  @override
  Future<ApiResult<BookingModel>> getBooking(String id) async {
    final booking = _store.bookings.where((b) => b.id == id).firstOrNull;
    if (booking == null) return ApiResult.failed(statusCode: 404);
    return MockStore.ok(booking);
  }

  @override
  Future<ApiResult<String?>> createBooking(BookingRequest request) {
    final id = _store.nextId();
    _store.bookings.add(
      BookingModel(
        id: id,
        clinicName: request.provider.name,
        petName: request.pet.name,
        branchName: request.branch.name,
        serviceName: request.service.name,
        specialistName: request.specialist.name,
        appointment: request.appointment,
        paymentMethod: request.payment,
        total: request.service.price,
        branchId: 1,
        serviceId: 1,
        teamMemberId: 1,
        status: BookingStatus.pending,
      ),
    );
    return MockStore.ok<String?>(id);
  }

  /// No gateway offline: the booking is marked paid and no page is opened.
  @override
  Future<ApiResult<String?>> initiatePayment(String bookingId) {
    final booking = _store.bookings.where((b) => b.id == bookingId).firstOrNull;
    if (booking != null) {
      _replace(booking.copyWith(status: BookingStatus.upcoming));
    }
    return MockStore.ok<String?>(null);
  }

  @override
  Future<ApiResult<dynamic>> cancelBooking(BookingModel booking) {
    _replace(booking.copyWith(status: BookingStatus.canceled));
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<dynamic>> rescheduleBooking(
    BookingModel booking,
    RescheduleRequest request,
  ) {
    _replace(booking.copyWith(appointment: request.appointment));
    return MockStore.ok<dynamic>(true);
  }

  /// Half-hour slots from 9 AM to 5:30 PM.
  @override
  Future<ApiResult<List<TimeSlot>>> getAvailableTimes(
    AvailableTimesQuery query,
  ) => MockStore.ok([
    for (var m = 9 * 60; m <= 17 * 60 + 30; m += 30)
      '${(m ~/ 60).toString().padLeft(2, '0')}:'
          '${(m % 60).toString().padLeft(2, '0')}',
  ]);

  void _replace(BookingModel booking) {
    final index = _store.bookings.indexWhere((b) => b.id == booking.id);
    if (index >= 0) _store.bookings[index] = booking;
  }
}
