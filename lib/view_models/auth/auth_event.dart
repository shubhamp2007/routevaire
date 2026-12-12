sealed class AuthEvent {
  const AuthEvent();
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthRegisterRequested({required this.email, required this.password});
}

class AuthVerifyEmailRequested extends AuthEvent {
  final String email;
  final String otp;

  const AuthVerifyEmailRequested({required this.email, required this.otp});
}

class AuthResendOtpRequested extends AuthEvent {
  final String email;

  const AuthResendOtpRequested({required this.email});
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});
}

class AuthForgotPasswordRequested extends AuthEvent {
  final String email;

  const AuthForgotPasswordRequested({required this.email});
}

class AuthVerifyResetOtpRequested extends AuthEvent {
  final String email;
  final String otp;

  const AuthVerifyResetOtpRequested({required this.email, required this.otp});
}

class AuthResetPasswordRequested extends AuthEvent {
  final String resetToken;
  final String newPassword;
  final String confirmPassword;

  const AuthResetPasswordRequested({
    required this.resetToken,
    required this.newPassword,
    required this.confirmPassword,
  });
}

class AuthRefreshTokenRequested extends AuthEvent {
  final String refreshToken;

  const AuthRefreshTokenRequested({required this.refreshToken});
}

class AuthLogoutRequested extends AuthEvent {
  final String refreshToken;

  const AuthLogoutRequested({required this.refreshToken});
}
