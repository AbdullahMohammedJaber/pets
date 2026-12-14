import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/domain/usecase/auth/auth_use_case.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/managment/auth/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthUseCase _useCase;

  AuthCubit({AuthUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().authUseCase,
      super(const AuthState());

  Future<void> login(LoginRequest request) =>
      _run(AuthAction.login, () => _useCase.login(request));

  Future<void> register(RegisterRequest request) =>
      _run(AuthAction.register, () => _useCase.register(request));

  Future<void> sendOtp(OtpRequest request) =>
      _run(AuthAction.sendOtp, () => _useCase.sendOtp(request));

  Future<void> verifyOtp(VerifyOtpRequest request) =>
      _run(AuthAction.verifyOtp, () => _useCase.verifyOtp(request));

  Future<void> resetPassword(ResetPasswordRequest request) =>
      _run(AuthAction.resetPassword, () => _useCase.resetPassword(request));

  Future<void> _run(
    AuthAction action,
    Future<ApiResult<dynamic>> Function() call,
  ) async {
    if (state.status == AuthStatus.loading) return;
    emit(AuthState(status: AuthStatus.loading, action: action));

    final result = await call();
    if (isClosed) return;

    if (result.isSuccess) {
      emit(
        AuthState(
          status: AuthStatus.success,
          action: action,
          message: result.messageAsString,
        ),
      );
      return;
    }

    final message =
        result.isNoInternet
            ? 'general.no_internet'.tr()
            : (result.messageAsString.isNotEmpty
                ? result.messageAsString
                : 'general.error'.tr());
    emit(
      AuthState(
        status: AuthStatus.failure,
        action: action,
        message: message,
        statusCode: result.statusCode,
      ),
    );
  }
}
