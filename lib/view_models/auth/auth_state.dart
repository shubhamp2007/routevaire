import '../../models/auth_tokens.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final AuthTokens tokens;

  const AuthAuthenticated(this.tokens);
}

class AuthRegistered extends AuthState {
  final String email;
  final String message;

  const AuthRegistered({required this.email, required this.message});
}

class AuthOtpSent extends AuthState {
  final String message;

  const AuthOtpSent(this.message);
}

class AuthForgotPasswordSent extends AuthState {
  final String email;
  final String message;

  const AuthForgotPasswordSent({required this.email, required this.message});
}

class AuthResetOtpVerified extends AuthState {
  final String resetToken;

  const AuthResetOtpVerified(this.resetToken);
}

class AuthPasswordReset extends AuthState {
  final String message;

  const AuthPasswordReset(this.message);
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);
}
