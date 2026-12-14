/// `data` of a successful `Auth/login` / `Auth/register-customer`:
///
/// `{userId, fullName, email, token, role}`; `token` is null until the email
/// is verified. The other fields are read in case the backend adds them.
///
/// The raw `data` map is kept in [raw] and persisted so new fields can be read
/// later without a migration.
class AuthResponse {
  final String? accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;
  final String? email;
  final String? phone;
  final String? role;
  final int? status;
  final int? relatedId;
  final Map<String, dynamic> raw;

  AuthResponse({
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
    this.email,
    this.phone,
    this.role,
    this.status,
    this.relatedId,
    this.raw = const {},
  });

  /// [json] is either the whole envelope `{success, ..., data}` or its `data`.
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data =
        json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : json;

    String? str(dynamic value) =>
        value == null || '$value'.isEmpty ? null : '$value';
    int? integer(dynamic value) =>
        value is int ? value : int.tryParse('${value ?? ''}');

    return AuthResponse(
      accessToken: str(data['token'] ?? data['accessToken']),
      refreshToken: str(data['refreshToken']),
      userId: str(data['userId']),
      userName: str(data['fullName'] ?? data['userName']),
      email: str(data['email']),
      phone: str(data['phoneNumber'] ?? data['phone']),
      role: str(data['role']),
      status: integer(data['status']),
      relatedId: integer(data['relatedId']),
      raw: data,
    );
  }

  /// Provider and admin accounts belong to other apps.
  bool get isCustomer => role == null || role!.toLowerCase() == 'customer';
}
