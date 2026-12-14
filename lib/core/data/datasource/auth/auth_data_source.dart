import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class AuthDataSource {
  Future<ApiResult<AuthResponse>> login(LoginRequest request);

  Future<ApiResult<dynamic>> register(RegisterRequest request);

  Future<ApiResult<dynamic>> sendOtp(OtpRequest request);

  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request);

  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request);

  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request);

  /// Permanently deletes the signed-in account; [password] confirms it.
  Future<ApiResult<dynamic>> deleteAccount(String password);

  /// Registers this device for push notifications of the signed-in user.
  Future<ApiResult<dynamic>> updateFcmToken(String token);
}

class AuthDataSourceImpl implements AuthDataSource {
  final DioClient _client;

  AuthDataSourceImpl(this._client);

  @override
  Future<ApiResult<AuthResponse>> login(LoginRequest request) {
    return _client.request<AuthResponse>(
      path: ApiService.login,
      method: 'POST',
      data: request.toJson(),
      converter: (json) => AuthResponse.fromJson(json),
      debugLogLabel: 'Auth/login',
    );
  }

  @override
  Future<ApiResult<dynamic>> register(RegisterRequest request) {
    return _client.request<dynamic>(
      path: ApiService.register,
      method: 'POST',
      data: request.toJson(),
      debugLogLabel: 'Auth/register-customer',
    );
  }

  @override
  Future<ApiResult<dynamic>> sendOtp(OtpRequest request) {
    return _client.request<dynamic>(
      path: ApiService.resendOtp,
      method: 'POST',
      queryParameters: request.toJson(),
      // A body-less POST is rejected by the server (411 Length Required).
      data: const <String, dynamic>{},
      debugLogLabel: 'Auth/resend-otp',
    );
  }

  @override
  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request) {
    return _client.request<AuthResponse>(
      path: ApiService.verifyOtp,
      method: 'POST',
      data: request.toJson(),
      converter: (json) => AuthResponse.fromJson(json),
      debugLogLabel: 'Auth/verify-email-otp',
    );
  }

  @override
  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request) {
    return _client.request<dynamic>(
      path: ApiService.resetPassword,
      method: 'POST',
      data: request.toJson(),
      debugLogLabel: 'Auth/reset-password',
    );
  }

  @override
  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request) {
    return _client.request<dynamic>(
      path: ApiService.changePassword,
      method: 'POST',
      data: request.toJson(),
      debugLogLabel: 'Auth/change-password',
    );
  }

  @override
  Future<ApiResult<dynamic>> deleteAccount(String password) {
    return _client.request<dynamic>(
      path: ApiService.deleteAccount,
      method: 'DELETE',
      data: {'password': password},
      debugLogLabel: 'Auth/delete-account',
    );
  }

  @override
  Future<ApiResult<dynamic>> updateFcmToken(String token) {
    return _client.request<dynamic>(
      path: ApiService.updateFcmToken,
      method: 'POST',
      data: {'fcmToken': token},
      debugLogLabel: 'Auth/update-fcm-token',
    );
  }
}
