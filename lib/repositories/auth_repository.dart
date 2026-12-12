import 'dart:io';

import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';
import '../services/dio.dart';
import '../services/storage.dart';

class AuthRepository {
  final DioClient _client;
  final TokenStorage _tokenStorage;

  AuthRepository(this._client, this._tokenStorage);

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
    final tokens = AuthTokens.fromJson(data);
    await _tokenStorage.saveTokens(tokens);
    return tokens;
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
    final tokens = AuthTokens.fromJson(data);
    await _tokenStorage.saveTokens(tokens);
    return tokens;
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

  Future<AuthTokens> refreshToken() async {
    final data = await _post('/auth/refresh');
    final tokens = AuthTokens.fromJson(data);
    await _tokenStorage.saveTokens(tokens);
    return tokens;
  }

  Future<AuthTokens?> checkAuthStatus() async {
    if (!await _client.hasCookiesFor('/auth/refresh')) {
      return null;
    }

    try {
      return await refreshToken();
    } on _AuthApiException catch (e) {
      if (e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 403) {
        await _tokenStorage.clearTokens();
        await _client.clearCookies();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _post('/auth/logout');
    } finally {
      await _tokenStorage.clearTokens();
      await _client.clearCookies();
    }
  }

  Future<Map<String, dynamic>> _post(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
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
