import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import '../models/auth_tokens.dart';
import 'storage.dart';

class DioClient {
  static const _publicAuthPaths = {
    '/auth/login',
    '/auth/register',
    '/auth/verify-email',
    '/auth/resend-otp',
    '/auth/forgot-password',
    '/auth/verify-reset-otp',
    '/auth/reset-password',
    '/auth/refresh',
  };

  final Dio dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;
  static late final PersistCookieJar cookieJar;
  Future<AuthTokens?>? _refreshFuture;

  DioClient(this._tokenStorage)
    : dio = Dio(_baseOptions()),
      _refreshDio = Dio(_baseOptions()) {
    final cookieManager = CookieManager(cookieJar);
    _refreshDio.interceptors.add(cookieManager);
    dio.interceptors.addAll([
      cookieManager,
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: (response, handler) => handler.next(response),
        onError: _onError,
      ),
    ]);
  }

  static BaseOptions _baseOptions() {
    return BaseOptions(
      baseUrl: dotenv.env['API_BASE_URL'] ?? '',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicAuthPaths.contains(options.path)) {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = error.requestOptions;
    final isUnauthorized = error.response?.statusCode == 401;
    final alreadyRetried = requestOptions.extra['_retried'] == true;
    final isPublicAuthPath = _publicAuthPaths.contains(requestOptions.path);

    if (!isUnauthorized || alreadyRetried || isPublicAuthPath) {
      return handler.next(error);
    }

    final newTokens = await _refreshAccessToken();
    if (newTokens == null) {
      return handler.next(error);
    }

    requestOptions.headers['Authorization'] = 'Bearer ${newTokens.accessToken}';
    requestOptions.extra['_retried'] = true;

    try {
      final response = await dio.fetch<dynamic>(requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  Future<AuthTokens?> _refreshAccessToken() {
    final inFlight = _refreshFuture;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _performRefresh().whenComplete(() {
      _refreshFuture = null;
    });
    _refreshFuture = future;
    return future;
  }

  Future<bool> hasCookiesFor(String path) async {
    final baseUrl = dio.options.baseUrl;
    if (baseUrl.isEmpty) {
      return false;
    }
    final normalizedBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final cookies = await cookieJar.loadForRequest(
      Uri.parse('$normalizedBase$normalizedPath'),
    );
    return cookies.isNotEmpty;
  }

  Future<void> clearCookies() => cookieJar.deleteAll();

  Future<AuthTokens?> _performRefresh() async {
    if (!await hasCookiesFor('/auth/refresh')) {
      await _tokenStorage.clearTokens();
      return null;
    }

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
      );
      final payload = response.data ?? {};
      final data = payload['data'] is Map<String, dynamic>
          ? payload['data'] as Map<String, dynamic>
          : payload;
      final tokens = AuthTokens.fromJson(data);
      await _tokenStorage.saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        await _tokenStorage.clearTokens();
        await clearCookies();
      }
      return null;
    }
  }
}
