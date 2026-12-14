import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';

/// `yyyy-MM-dd` of [day], as the booking endpoints expect dates.
String bookingDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// `HH:mm` of [at].
String bookingTime(DateTime at) =>
    '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

int? _id(String value) => int.tryParse(value);

/// What "Book Appointment" collects; [payment] is chosen on the summary.
/// Keeps the picked objects so the summary can show their names.
class BookingRequest {
  final ProviderModel provider;
  final PetModel pet;
  final Branch branch;
  final ProviderService service;
  final TeamMember specialist;
  final DateTime appointment;
  final PaymentMethod? payment;

  const BookingRequest({
    required this.provider,
    required this.pet,
    required this.branch,
    required this.service,
    required this.specialist,
    required this.appointment,
    this.payment,
  });

  BookingRequest withPayment(PaymentMethod method) => BookingRequest(
    provider: provider,
    pet: pet,
    branch: branch,
    service: service,
    specialist: specialist,
    appointment: appointment,
    payment: method,
  );

  /// Body of `POST customer/bookings` (`CreateBookingDto`).
  Map<String, dynamic> toJson() => {
    'petId': _id(pet.id),
    'branchId': _id(branch.id),
    'serviceId': _id(service.id),
    'teamMemberId': _id(specialist.id),
    'bookingDate': bookingDay(appointment),
    'startTime': bookingTime(appointment),
  };
}

/// Query of `GET customer/bookings/available-times`.
class AvailableTimesQuery {
  final int branchId;
  final int serviceId;
  final int teamMemberId;
  final DateTime day;

  const AvailableTimesQuery({
    required this.branchId,
    required this.serviceId,
    required this.teamMemberId,
    required this.day,
  });

  /// From the picks on "Book Appointment"; null when an id isn't numeric
  /// (mock providers).
  static AvailableTimesQuery? of({
    required Branch branch,
    required ProviderService service,
    required TeamMember specialist,
    required DateTime day,
  }) {
    final branchId = _id(branch.id);
    final serviceId = _id(service.id);
    final teamMemberId = _id(specialist.id);
    if (branchId == null || serviceId == null || teamMemberId == null) {
      return null;
    }
    return AvailableTimesQuery(
      branchId: branchId,
      serviceId: serviceId,
      teamMemberId: teamMemberId,
      day: day,
    );
  }

  Map<String, dynamic> toQuery() => {
    'BranchId': branchId,
    'ServiceId': serviceId,
    'TeamMemberId': teamMemberId,
    'Date': bookingDay(day),
  };
}

/// Body of `PUT customer/bookings/{id}/reschedule`.
class RescheduleRequest {
  final DateTime appointment;

  const RescheduleRequest(this.appointment);

  Map<String, dynamic> toJson() => {
    'newBookingDate': bookingDay(appointment),
    'newStartTime': bookingTime(appointment),
  };
}
