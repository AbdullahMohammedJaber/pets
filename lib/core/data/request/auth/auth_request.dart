enum OtpChannel { phone, email }

enum OtpPurpose { register, resetPassword }

/// Body of `Auth/login`.
class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

/// Body of `Auth/register-customer`. [phone] already carries its country code.
class RegisterRequest {
  final String userName;
  final String phone;
  final String email;
  final String password;
  final String confirmPassword;

  const RegisterRequest({
    required this.userName,
    required this.phone,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
    'fullName': userName,
    'phoneNumber': phone,
    'email': email,
    'password': password,
    'confirmPassword': confirmPassword,
  };
}

/// Query of `Auth/resend-otp`. The backend only sends codes by email.
///
/// [password] is set for a sign-up code: the backend doesn't sign the user
/// in when the email is verified, so the app logs in with it right after.
class OtpRequest {
  final String target;
  final OtpChannel channel;
  final OtpPurpose purpose;
  final String? password;

  const OtpRequest({
    required this.target,
    required this.channel,
    required this.purpose,
    this.password,
  });

  Map<String, dynamic> toJson() => {'email': target};
}

/// Body of `Auth/verify-email-otp`.
class VerifyOtpRequest {
  final OtpRequest otp;
  final String code;

  const VerifyOtpRequest({required this.otp, required this.code});

  Map<String, dynamic> toJson() => {...otp.toJson(), 'code': code};
}

/// Body of `Auth/change-password`, for the signed-in user.
class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  const ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
    'currentPassword': currentPassword,
    'newPassword': newPassword,
    'confirmPassword': confirmPassword,
  };
}

/// Body of `Auth/reset-password`, sent after the reset OTP was verified.
/// The backend ignores [code] for now; it is sent so the reset keeps working
/// once the backend starts checking it.
class ResetPasswordRequest {
  final String email;
  final String code;
  final String password;
  final String confirmPassword;

  const ResetPasswordRequest({
    required this.email,
    required this.code,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'code': code,
    'newPassword': password,
    'confirmPassword': confirmPassword,
  };
}
