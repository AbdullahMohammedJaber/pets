import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class BookingDataSource {
  Future<ApiResult<List<BookingModel>>> getBookings();

  Future<ApiResult<BookingModel>> getBooking(String id);

  /// Resolves to the new booking's id (null when the body has none).
  Future<ApiResult<String?>> createBooking(BookingRequest request);

  /// Resolves to the payment page's URL.
  Future<ApiResult<String?>> initiatePayment(String bookingId);

  Future<ApiResult<dynamic>> cancelBooking(BookingModel booking);

  Future<ApiResult<dynamic>> rescheduleBooking(
    BookingModel booking,
    RescheduleRequest request,
  );

  Future<ApiResult<List<TimeSlot>>> getAvailableTimes(
    AvailableTimesQuery query,
  );
}

class BookingDataSourceImpl implements BookingDataSource {
  /// The Bookings tab shows every booking at once.
  static const _pageSize = 100;

  final DioClient _client;

  BookingDataSourceImpl(this._client);

  @override
  Future<ApiResult<List<BookingModel>>> getBookings() => _client.request(
    path: ApiService.bookings,
    method: 'GET',
    queryParameters: {'PageNumber': 1, 'PageSize': _pageSize},
    converter: (json) {
      var data = json is Map ? json['data'] : json;
      if (data is Map) data = data['items'];
      final list = [
        for (final item in data as List? ?? const [])
          BookingModel.fromJson(Map<String, dynamic>.from(item)),
      ]..sort((a, b) => b.appointment.compareTo(a.appointment));
      return list;
    },
    debugLogLabel: 'customer/bookings',
  );

  @override
  Future<ApiResult<BookingModel>> getBooking(String id) => _client.request(
    path: ApiService.path(ApiService.bookingDetails, {'id': id}),
    method: 'GET',
    converter:
        (json) => BookingModel.fromJson(
          Map<String, dynamic>.from(
            json is Map && json['data'] is Map ? json['data'] : json,
          ),
        ),
    debugLogLabel: 'customer/bookings/details',
  );

  @override
  Future<ApiResult<String?>> createBooking(BookingRequest request) =>
      _client.request(
        path: ApiService.bookings,
        method: 'POST',
        data: request.toJson(),
        converter: createdBookingId,
        debugLogLabel: 'customer/bookings/create',
      );

  @override
  Future<ApiResult<String?>> initiatePayment(String bookingId) =>
      _client.request(
        path: ApiService.path(ApiService.initiatePayment, {
          'bookingId': bookingId,
        }),
        method: 'POST',
        // A body-less request is rejected by the server (411 Length Required).
        data: const <String, dynamic>{},
        converter: paymentUrlOf,
        debugLogLabel: 'Payments/initiate',
      );

  @override
  Future<ApiResult<dynamic>> cancelBooking(BookingModel booking) =>
      _client.request(
        path: ApiService.path(ApiService.cancelBooking, {'id': booking.id}),
        method: 'PUT',
        // A body-less request is rejected by the server (411 Length Required).
        data: const <String, dynamic>{},
        debugLogLabel: 'customer/bookings/cancel',
      );

  @override
  Future<ApiResult<dynamic>> rescheduleBooking(
    BookingModel booking,
    RescheduleRequest request,
  ) => _client.request(
    path: ApiService.path(ApiService.rescheduleBooking, {'id': booking.id}),
    method: 'PUT',
    data: request.toJson(),
    debugLogLabel: 'customer/bookings/reschedule',
  );

  @override
  Future<ApiResult<List<TimeSlot>>> getAvailableTimes(
    AvailableTimesQuery query,
  ) => _client.request(
    path: ApiService.availableTimes,
    method: 'GET',
    queryParameters: query.toQuery(),
    converter: parseTimeSlots,
    debugLogLabel: 'customer/bookings/available-times',
  );
}
