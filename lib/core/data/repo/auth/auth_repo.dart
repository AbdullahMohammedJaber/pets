import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:pets/core/data/datasource/auth/auth_data_source.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/fcm/fcm.dart';

abstract class AuthRepo {
  Future<ApiResult<AuthResponse>> login(LoginRequest request);

  Future<ApiResult<dynamic>> register(RegisterRequest request);

  Future<ApiResult<dynamic>> sendOtp(OtpRequest request);

  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request);

  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request);

  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request);

  Future<ApiResult<dynamic>> deleteAccount(String password);

  /// Sends this device's push token ([token], else the current one) for the
  /// signed-in user. Never fails loudly: pushes are optional.
  Future<void> sendPushToken([String? token]);
}

/// Persists the session whenever the backend signs the user in.
class AuthRepoImpl implements AuthRepo {
  final AuthDataSource _dataSource;

  AuthRepoImpl(this._dataSource);

  @override
  Future<ApiResult<AuthResponse>> login(LoginRequest request) async {
    final result = await _dataSource.login(request);
    if (result.isSuccess && result.data?.isCustomer == false) {
      return ApiResult.failed(message: 'auth.errors.not_customer'.tr());
    }
    await _saveSession(result);
    // Fire-and-forget: a failure here must not block signing in.
    if (result.isSuccess && HelperAuth.isLoggedIn) unawaited(sendPushToken());
    return result;
  }

  @override
  Future<void> sendPushToken([String? token]) async {
    if (!HelperAuth.isLoggedIn) return;
    try {
      final value = token ?? await NotificationService().getFcmToken();
      if (value == null || value.isEmpty) return;
      await _dataSource.updateFcmToken(value);
    } catch (_) {}
  }

  @override
  Future<ApiResult<dynamic>> register(RegisterRequest request) {
    return _dataSource.register(request);
  }

  @override
  Future<ApiResult<dynamic>> sendOtp(OtpRequest request) {
    return _dataSource.sendOtp(request);
  }

  /// Verifying the sign-up code signs the new user in. The backend returns no
  /// token for it, so the app logs in with the password typed at sign up.
  @override
  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request) async {
    final result = await _dataSource.verifyOtp(request);
    final otp = request.otp;
    if (otp.purpose != OtpPurpose.register || !result.isSuccess) return result;

    if (result.data?.accessToken?.isNotEmpty == true) {
      await _saveSession(result);
      return result;
    }
    if (otp.password == null) return result;
    return login(LoginRequest(email: otp.target, password: otp.password!));
  }

  @override
  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request) {
    return _dataSource.resetPassword(request);
  }

  @override
  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request) {
    return _dataSource.changePassword(request);
  }

  @override
  Future<ApiResult<dynamic>> deleteAccount(String password) {
    return _dataSource.deleteAccount(password);
  }

  Future<void> _saveSession(ApiResult<AuthResponse> result) async {
    final auth = result.data;
    if (result.isSuccess && auth?.accessToken?.isNotEmpty == true) {
      await HelperAuth.saveSession(auth!);
    }
  }
}
