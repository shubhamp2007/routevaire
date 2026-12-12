import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckAuth);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthVerifyEmailRequested>(_onVerifyEmail);
    on<AuthResendOtpRequested>(_onResendOtp);
    on<AuthLoginRequested>(_onLogin);
    on<AuthForgotPasswordRequested>(_onForgotPassword);
    on<AuthVerifyResetOtpRequested>(_onVerifyResetOtp);
    on<AuthResetPasswordRequested>(_onResetPassword);
    on<AuthRefreshTokenRequested>(_onRefreshToken);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheckAuth(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final tokens = await _repository.checkAuthStatus();
    if (tokens != null) {
      emit(AuthAuthenticated(tokens));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final message = await _repository.register(
        email: event.email,
        password: event.password,
      );
      emit(AuthRegistered(email: event.email, message: message));
    });
  }

  Future<void> _onVerifyEmail(
    AuthVerifyEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final tokens = await _repository.verifyEmail(
        email: event.email,
        otp: event.otp,
      );
      emit(AuthAuthenticated(tokens));
    });
  }

  Future<void> _onResendOtp(
    AuthResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final message = await _repository.resendOtp(email: event.email);
      emit(AuthOtpSent(message));
    });
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final tokens = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(tokens));
    });
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final message = await _repository.forgotPassword(email: event.email);
      emit(AuthForgotPasswordSent(email: event.email, message: message));
    });
  }

  Future<void> _onVerifyResetOtp(
    AuthVerifyResetOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final resetToken = await _repository.verifyResetOtp(
        email: event.email,
        otp: event.otp,
      );
      emit(AuthResetOtpVerified(resetToken));
    });
  }

  Future<void> _onResetPassword(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final message = await _repository.resetPassword(
        resetToken: event.resetToken,
        newPassword: event.newPassword,
        confirmPassword: event.confirmPassword,
      );
      emit(AuthPasswordReset(message));
    });
  }

  Future<void> _onRefreshToken(
    AuthRefreshTokenRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      final tokens = await _repository.refreshToken();
      emit(AuthAuthenticated(tokens));
    });
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(emit, () async {
      await _repository.logout();
      emit(const AuthLoggedOut());
    });
  }

  Future<void> _run(
    Emitter<AuthState> emit,
    Future<void> Function() action,
  ) async {
    emit(const AuthLoading());
    try {
      await action();
    } catch (e) {
      emit(AuthFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
