import 'package:pets/core/data/datasource/auth/auth_data_source.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/core/server/result.dart';

/// Stands in for the backend while there is none (see `useMockData`): every
/// call succeeds after a short delay, and signing in returns a fake session.
/// Any 6-digit OTP is accepted.
class AuthMockDataSource implements AuthDataSource {
  static const _delay = Duration(milliseconds: 700);

  Future<ApiResult<T>> _ok<T>(T data) async {
    await Future.delayed(_delay);
    return ApiResult.success(data, statusCode: 200);
  }

  AuthResponse _session({required String email, String? userName}) {
    final data = {
      'token': 'mock-access-token',
      'refreshToken': 'mock-refresh-token',
      'userId': '1',
      'userName': userName ?? email.split('@').first,
      'email': email,
    };
    return AuthResponse.fromJson(data);
  }

  @override
  Future<ApiResult<AuthResponse>> login(LoginRequest request) =>
      _ok(_session(email: request.email));

  @override
  Future<ApiResult<dynamic>> register(RegisterRequest request) =>
      _ok<dynamic>(true);

  @override
  Future<ApiResult<dynamic>> sendOtp(OtpRequest request) => _ok<dynamic>(true);

  @override
  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request) =>
      _ok(_session(email: request.otp.target));

  @override
  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request) =>
      _ok<dynamic>(true);

  @override
  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request) =>
      _ok<dynamic>(true);

  @override
  Future<ApiResult<dynamic>> deleteAccount(String password) =>
      _ok<dynamic>(true);

  @override
  Future<ApiResult<dynamic>> updateFcmToken(String token) => _ok<dynamic>(true);
}
