import 'package:equatable/equatable.dart';

enum AuthAction { login, register, sendOtp, verifyOtp, resetPassword }

enum AuthStatus { initial, loading, success, failure }

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthAction? action;
  final String message;

  /// Backend status code of a failure, e.g. 403 for an unverified email.
  final int? statusCode;

  const AuthState({
    this.status = AuthStatus.initial,
    this.action,
    this.message = '',
    this.statusCode,
  });

  bool isLoading(AuthAction value) =>
      status == AuthStatus.loading && action == value;

  /// Login was refused because the email still needs its OTP.
  bool get isEmailNotVerified =>
      status == AuthStatus.failure &&
      action == AuthAction.login &&
      statusCode == 403;

  @override
  List<Object?> get props => [status, action, message, statusCode];
}
