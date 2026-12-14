import 'package:equatable/equatable.dart';

enum BookingStatus {
  /// Created but not paid yet (or the payment failed): offers "Pay".
  pending,
  upcoming,
  completed,
  canceled;

  String get labelKey => 'bookings.status.$name';

  /// The backend's enum: Pending = 1, Confirmed = 2, InProgress = 3,
  /// Completed = 4, Cancelled = 5, Rejected = 6 — sent as the number or
  /// its name.
  static BookingStatus from(dynamic value) {
    final text = '${value ?? ''}'.trim().toLowerCase();
    switch (int.tryParse(text)) {
      case 1:
        return pending;
      case 4:
        return completed;
      case 5:
      case 6:
        return canceled;
      case 2:
      case 3:
        return upcoming;
    }
    if (text.contains('pend')) return pending;
    if (text.contains('cancel') || text.contains('reject')) return canceled;
    if (text.contains('complet') || text.contains('done')) return completed;
    return upcoming;
  }
}

enum PaymentMethod {
  card,
  paypal,
  knet;

  String get labelKey => 'booking.payment.$name';

  static PaymentMethod? fromName(String? value) {
    for (final method in values) {
      if (method.name == value?.toLowerCase()) return method;
    }
    return null;
  }
}

/// An item of `customer/bookings`. The response's field names aren't
/// documented yet, so common spellings (and nested objects) are read.
/// [branchId], [serviceId] and [teamMemberId] are kept to look up free
/// times when rescheduling.
class BookingModel extends Equatable {
  final String id;
  final String clinicName;
  final String petName;
  final String branchName;
  final String serviceName;
  final String specialistName;
  final DateTime appointment;
  final PaymentMethod? paymentMethod;
  final double total;
  final BookingStatus status;
  final int? branchId;
  final int? serviceId;
  final int? teamMemberId;

  const BookingModel({
    required this.id,
    required this.clinicName,
    required this.petName,
    required this.branchName,
    required this.serviceName,
    required this.specialistName,
    required this.appointment,
    required this.total,
    this.paymentMethod,
    this.status = BookingStatus.upcoming,
    this.branchId,
    this.serviceId,
    this.teamMemberId,
  });

  /// Whether it can still be canceled or moved.
  bool get isUpcoming =>
      status == BookingStatus.upcoming || status == BookingStatus.pending;

  /// Unpaid (never paid or the payment failed): shows "Pay".
  bool get needsPayment => status == BookingStatus.pending;

  /// Whether [reschedule] has what `available-times` needs.
  bool get canLookUpTimes =>
      branchId != null && serviceId != null && teamMemberId != null;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    String text(List<String> keys) {
      for (final key in keys) {
        dynamic value = json;
        for (final part in key.split('.')) {
          value = value is Map ? value[part] : null;
        }
        if (value != null && '$value'.isNotEmpty) return '$value';
      }
      return '';
    }

    int? integer(List<String> keys) => int.tryParse(text(keys));

    return BookingModel(
      id: text(['id', 'bookingId']),
      clinicName: text([
        'providerName',
        'clinicName',
        'provider.name',
        'provider.providerName',
      ]),
      petName: text(['petName', 'pet.name']),
      branchName: text(['branchName', 'branch.name']),
      serviceName: text(['serviceName', 'service.name']),
      specialistName: text([
        'teamMemberName',
        'specialistName',
        'teamMember.name',
        'teamMember.fullName',
      ]),
      appointment:
          _formattedAppointment(text(['appointmentFormatted'])) ??
          _appointment(
            text(['bookingDate', 'date', 'appointment']),
            text(['startTime', 'time']),
          ),
      paymentMethod: PaymentMethod.fromName(text(['paymentMethod'])),
      total:
          double.tryParse(
            text(['totalPrice', 'total', 'price', 'servicePrice', 'amount']),
          ) ??
          0,
      status: BookingStatus.from(text(['status', 'bookingStatus'])),
      branchId: integer(['branchId', 'branch.id']),
      serviceId: integer(['serviceId', 'service.id']),
      teamMemberId: integer(['teamMemberId', 'teamMember.id']),
    );
  }

  /// `bookingDate` ("2026-11-05T00:00:00") plus `startTime` ("10:30" or
  /// "10:30:00"), read as the provider's local time.
  static const _months = [
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];

  /// The list's `appointmentFormatted`, "Nov 10 / 10:00 AM" (the list has
  /// no `bookingDate` / `startTime`). It carries no year: the one putting
  /// it nearest to today is used.
  static DateTime? _formattedAppointment(String value) {
    final match = RegExp(
      r'^([A-Za-z]{3})[A-Za-z]*\s+(\d{1,2})\s*/\s*(\d{1,2}):(\d{2})\s*([AaPp][Mm])?',
    ).firstMatch(value.trim());
    if (match == null) return null;
    final month = _months.indexOf(match[1]!.toLowerCase()) + 1;
    if (month == 0) return null;
    final day = int.parse(match[2]!);
    var hour = int.parse(match[3]!);
    final minute = int.parse(match[4]!);
    final period = match[5]?.toLowerCase();
    if (period == 'pm' && hour < 12) hour += 12;
    if (period == 'am' && hour == 12) hour = 0;

    final now = DateTime.now();
    DateTime inYear(int year) => DateTime(year, month, day, hour, minute);
    return [now.year - 1, now.year, now.year + 1]
        .map(inYear)
        .reduce(
          (a, b) => a.difference(now).abs() <= b.difference(now).abs() ? a : b,
        );
  }

  static DateTime _appointment(String date, String time) {
    final day = DateTime.tryParse(date) ?? DateTime.now();
    final parts = time.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (hour == null) return day;
    return DateTime(day.year, day.month, day.day, hour, minute ?? 0);
  }

  BookingModel copyWith({BookingStatus? status, DateTime? appointment}) =>
      BookingModel(
        id: id,
        clinicName: clinicName,
        petName: petName,
        branchName: branchName,
        serviceName: serviceName,
        specialistName: specialistName,
        appointment: appointment ?? this.appointment,
        paymentMethod: paymentMethod,
        total: total,
        status: status ?? this.status,
        branchId: branchId,
        serviceId: serviceId,
        teamMemberId: teamMemberId,
      );

  @override
  List<Object?> get props => [
    id,
    clinicName,
    petName,
    branchName,
    serviceName,
    specialistName,
    appointment,
    total,
    status,
  ];
}

/// The new booking's id in `POST customer/bookings`' body (`data` being the
/// id itself or an object holding `id` / `bookingId`), or null.
String? createdBookingId(dynamic json) {
  final data = json is Map && json.containsKey('data') ? json['data'] : json;
  final id =
      data is Map
          ? (data['id'] ?? data['bookingId'] ?? data['booking']?['id'])
          : data;
  if (id is num || (id is String && int.tryParse(id) != null)) return '$id';
  return null;
}

/// The gateway page in `Payments/initiate/{bookingId}`' body. The backend
/// sends it as `data` itself (a MyFatoorah invoice URL); an object holding
/// it is still accepted, taking its first http(s) field.
String? paymentUrlOf(dynamic json) {
  String? find(dynamic value) {
    if (value is String) {
      final text = value.trim();
      return text.startsWith('http') ? text : null;
    }
    if (value is Map) {
      for (final key in const [
        'paymentUrl',
        'url',
        'redirectUrl',
        'checkoutUrl',
        'invoiceUrl',
        'link',
      ]) {
        final url = find(value[key]);
        if (url != null) return url;
      }
      for (final item in value.values) {
        final url = find(item);
        if (url != null) return url;
      }
    }
    return null;
  }

  return find(json is Map && json.containsKey('data') ? json['data'] : json) ??
      find(json);
}

/// A free start time from `available-times`, "HH:mm".
typedef TimeSlot = String;

/// Reads `available-times`' `data`: a list of times ("10:30", "10:30:00")
/// or of objects holding one (`startTime` / `time`).
List<TimeSlot> parseTimeSlots(dynamic json) {
  var data = json is Map ? json['data'] : json;
  if (data is Map) data = data['items'] ?? data['availableTimes'];
  final slots = <TimeSlot>[];
  for (final item in data as List? ?? const []) {
    final raw =
        item is Map
            ? (item['startTime'] ?? item['time'] ?? item['slot'])
            : item;
    final parts = '${raw ?? ''}'.split(':');
    final hour = int.tryParse(parts.first);
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (hour == null || minute == null) continue;
    slots.add(
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
    );
  }
  return slots;
}
