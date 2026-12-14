import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

/// The user's bookings (the Bookings tab), kept in sync when a booking is
/// made, canceled or moved.
class BookingsCubit extends DataCubit<List<BookingModel>> {
  final BookingUseCase _useCase;

  BookingsCubit({BookingUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().bookingUseCase;

  @override
  Future<ApiResult<List<BookingModel>>> fetch() => _useCase.getBookings();

  /// Creates the booking (resolving to its id), then reloads the list: the
  /// backend's copy has the id, price and status.
  Future<ApiResult<String?>> book(BookingRequest request) async {
    final result = await _useCase.createBooking(request);
    if (result.isSuccess && !isClosed) await load();
    return result;
  }

  /// Starts paying [bookingId]; resolves to the gateway page's URL.
  Future<ApiResult<String?>> initiatePayment(String bookingId) =>
      _useCase.initiatePayment(bookingId);

  Future<ApiResult<dynamic>> cancel(BookingModel booking) async {
    final result = await _useCase.cancelBooking(booking);
    if (result.isSuccess && !isClosed) {
      _replace(booking.copyWith(status: BookingStatus.canceled));
      await refresh(booking.id);
    }
    return result;
  }

  Future<ApiResult<dynamic>> reschedule(
    BookingModel booking,
    DateTime appointment,
  ) async {
    final result = await _useCase.rescheduleBooking(
      booking,
      RescheduleRequest(appointment),
    );
    if (result.isSuccess && !isClosed) {
      _replace(booking.copyWith(appointment: appointment));
      await refresh(booking.id);
    }
    return result;
  }

  /// Fetches [id]'s details and updates it in the list; resolves to them
  /// (null when the request failed).
  Future<BookingModel?> refresh(String id) async {
    final result = await _useCase.getBooking(id);
    final booking = result.data;
    if (!result.isSuccess || booking == null) return null;
    if (!isClosed) _replace(booking);
    return booking;
  }

  void _replace(BookingModel booking) {
    final list = state.data;
    if (list == null) return;
    setData([for (final b in list) b.id == booking.id ? booking : b]);
  }
}

/// Free start times for one branch / service / specialist on a day.
class AvailableTimesCubit extends DataCubit<List<TimeSlot>> {
  final BookingUseCase _useCase;
  AvailableTimesQuery? _query;

  AvailableTimesCubit({BookingUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().bookingUseCase;

  /// Loads [query]'s times, or clears them when it's null (picks missing).
  Future<void> loadFor(AvailableTimesQuery? query) {
    _query = query;
    emit(DataState<List<TimeSlot>>());
    if (query == null) return Future.value();
    return load();
  }

  @override
  Future<ApiResult<List<TimeSlot>>> fetch() async {
    final query = _query;
    if (query == null) return ApiResult.success(const []);
    final result = await _useCase.getAvailableTimes(query);
    // A newer query replaced this one while it was loading.
    if (!identical(query, _query)) return ApiResult.success(const []);
    return result;
  }
}
