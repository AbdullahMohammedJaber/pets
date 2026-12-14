import 'package:pets/core/data/datasource/booking/booking_data_source.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/server/result.dart';

abstract class BookingRepo {
  Future<ApiResult<List<BookingModel>>> getBookings();

  Future<ApiResult<BookingModel>> getBooking(String id);

  Future<ApiResult<String?>> createBooking(BookingRequest request);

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

class BookingRepoImpl implements BookingRepo {
  final BookingDataSource _dataSource;

  BookingRepoImpl(this._dataSource);

  @override
  Future<ApiResult<List<BookingModel>>> getBookings() =>
      _dataSource.getBookings();

  @override
  Future<ApiResult<BookingModel>> getBooking(String id) =>
      _dataSource.getBooking(id);

  @override
  Future<ApiResult<String?>> createBooking(BookingRequest request) =>
      _dataSource.createBooking(request);

  @override
  Future<ApiResult<String?>> initiatePayment(String bookingId) =>
      _dataSource.initiatePayment(bookingId);

  @override
  Future<ApiResult<dynamic>> cancelBooking(BookingModel booking) =>
      _dataSource.cancelBooking(booking);

  @override
  Future<ApiResult<dynamic>> rescheduleBooking(
    BookingModel booking,
    RescheduleRequest request,
  ) => _dataSource.rescheduleBooking(booking, request);

  @override
  Future<ApiResult<List<TimeSlot>>> getAvailableTimes(
    AvailableTimesQuery query,
  ) => _dataSource.getAvailableTimes(query);
}
