import 'dart:io';

import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';
import '../service.dart';

class AuthRepository {
  final DioClient _client;

  AuthRepository(this._client);

  Future<String> register({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _post('/auth/register', {
        'email': email,
        'password': password,
      });
      return data['message'] as String? ?? 'Registration successful';
    } on _AuthApiException catch (e) {
      if (_isOtpCooldownError(e)) {
        return e.message;
      }
      rethrow;
    }
  }

  Future<AuthTokens> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final data = await _post('/auth/verify-email', {
      'email': email,
      'otp': otp,
    });
    return AuthTokens.fromJson(data);
  }

  Future<String> resendOtp({required String email}) async {
    final data = await _post('/auth/resend-otp', {'email': email});
    return data['message'] as String? ?? 'OTP sent';
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final data = await _post('/auth/login', {
      'email': email,
      'password': password,
    });
    return AuthTokens.fromJson(data);
  }

  Future<String> forgotPassword({required String email}) async {
    final data = await _post('/auth/forgot-password', {'email': email});
    return data['message'] as String? ?? 'OTP sent';
  }

  Future<String> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    final data = await _post('/auth/verify-reset-otp', {
      'email': email,
      'otp': otp,
    });
    return data['reset_token'] as String;
  }

  Future<String> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final data = await _post('/auth/reset-password', {
      'reset_token': resetToken,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    });
    return data['message'] as String? ?? 'Password reset successful';
  }

  Future<AuthTokens> refreshToken({required String refreshToken}) async {
    final data = await _post('/auth/refresh', {
      'refresh_token': refreshToken,
    });
    return AuthTokens.fromJson(data);
  }

  Future<void> logout({required String refreshToken}) async {
    await _post('/auth/logout', {'refresh_token': refreshToken});
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: body,
      );
      final payload = response.data ?? {};
      final data = payload['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return payload;
    } on DioException catch (e) {
      throw _AuthApiException(
        _extractError(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  bool _isOtpCooldownError(_AuthApiException error) {
    if (error.statusCode != 429) return false;
    return error.message.toLowerCase().contains(
      'please wait before requesting another otp',
    );
  }

  String _extractError(DioException e) {
    final body = e.response?.data;
    if (body is Map<String, dynamic>) {
      final error = body['error'] ?? body['message'];
      if (error is String && error.isNotEmpty) {
        return error;
      }
    }
    if (_isNetworkError(e)) {
      return 'Network error';
    }
    return e.message ?? 'Something went wrong';
  }

  bool _isNetworkError(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      DioExceptionType.unknown => e.error is SocketException,
      _ => false,
    };
  }
}

class _AuthApiException implements Exception {
  final String message;
  final int? statusCode;

  const _AuthApiException(this.message, {this.statusCode});

  @override
  String toString() => 'Exception: $message';
}
