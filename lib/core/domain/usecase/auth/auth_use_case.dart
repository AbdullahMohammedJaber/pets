import 'package:pets/core/data/repo/auth/auth_repo.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/core/server/result.dart';

class AuthUseCase {
  final AuthRepo _repo;

  AuthUseCase(this._repo);

  Future<ApiResult<AuthResponse>> login(LoginRequest request) =>
      _repo.login(request);

  Future<ApiResult<dynamic>> register(RegisterRequest request) =>
      _repo.register(request);

  Future<ApiResult<dynamic>> sendOtp(OtpRequest request) =>
      _repo.sendOtp(request);

  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request) =>
      _repo.verifyOtp(request);

  Future<ApiResult<dynamic>> resetPassword(ResetPasswordRequest request) =>
      _repo.resetPassword(request);

  Future<ApiResult<dynamic>> changePassword(ChangePasswordRequest request) =>
      _repo.changePassword(request);

  Future<ApiResult<dynamic>> deleteAccount(String password) =>
      _repo.deleteAccount(password);

  Future<void> sendPushToken([String? token]) => _repo.sendPushToken(token);
}
