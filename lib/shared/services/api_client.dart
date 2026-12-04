import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_config.dart';

class ApiClient {
  ApiClient._() {
    final options = BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    );
    dio = Dio(options);
    _refreshDio = Dio(options);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isAuthEndpoint(options.path)) {
            final scope = _scopeForPath(options.path);
            final token = await _storage.read(key: _accessTokenKey(scope));
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: _handleError,
      ),
    );
  }

  static final instance = ApiClient._();

  static const _legacyAccessTokenKey = 'yo_deliver_access_token';
  static const _legacyRefreshTokenKey = 'yo_deliver_refresh_token';
  final Map<String, Future<String?>> _refreshFutures = {};

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  late final Dio dio;
  late final Dio _refreshDio;

  Future<void> saveTokens({
    required String role,
    required String accessToken,
    required String refreshToken,
  }) async {
    final scope = _scopeForRole(role);
    await _storage.write(key: _accessTokenKey(scope), value: accessToken);
    await _storage.write(key: _refreshTokenKey(scope), value: refreshToken);
    await _storage.delete(key: _legacyAccessTokenKey);
    await _storage.delete(key: _legacyRefreshTokenKey);
  }

  Future<void> clearTokens({required String role}) async {
    final scope = _scopeForRole(role);
    await _storage.delete(key: _accessTokenKey(scope));
    await _storage.delete(key: _refreshTokenKey(scope));
  }

  String _scopeForRole(String role) =>
      role == 'restaurant_owner' ? 'owner' : 'customer';

  String _accessTokenKey(String scope) => 'yo_deliver_${scope}_access_token';

  String _refreshTokenKey(String scope) =>
      'yo_deliver_${scope}_refresh_token';

  Future<String?> _readRefreshToken(String scope) =>
      _storage.read(key: _refreshTokenKey(scope));

  String _scopeForPath(String path) {
    var normalizedPath = Uri.tryParse(path)?.path ?? path;
    normalizedPath = normalizedPath.replaceFirst(RegExp(r'^/?api/'), '');
    normalizedPath = normalizedPath.replaceFirst(RegExp(r'^/'), '');
    return normalizedPath.startsWith('owner/') ? 'owner' : 'customer';
  }

  bool _isAuthEndpoint(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return normalizedPath.endsWith('/auth/login') ||
        normalizedPath.endsWith('/auth/register') ||
        normalizedPath.endsWith('/auth/refresh') ||
        normalizedPath.endsWith('/auth/logout');
  }

  Future<String?> _refreshAccessTokenFor(String scope) async {
    final current = _refreshFutures[scope];
    if (current != null) return current;

    final refreshFuture = _performRefresh(scope);
    _refreshFutures[scope] = refreshFuture;
    try {
      return await refreshFuture;
    } finally {
      if (identical(_refreshFutures[scope], refreshFuture)) {
        _refreshFutures.remove(scope);
      }
    }
  }

  Future<String?> _performRefresh(String scope) async {
    final refreshToken = await _readRefreshToken(scope);
    if (refreshToken == null) return null;

    try {
      final response = await _refreshDio.post<dynamic>(
        scope == 'owner' ? 'owner/auth/refresh' : 'auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data;
      if (data is! Map ||
          data['accessToken'] is! String ||
          data['refreshToken'] is! String) {
        throw const FormatException('The refresh response is invalid.');
      }
      final accessToken = data['accessToken'] as String;
      await saveTokens(
        role: scope == 'owner' ? 'restaurant_owner' : 'customer',
        accessToken: accessToken,
        refreshToken: data['refreshToken'] as String,
      );
      return accessToken;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await clearTokens(
          role: scope == 'owner' ? 'restaurant_owner' : 'customer',
        );
      }
      rethrow;
    }
  }

  Future<void> _handleError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        _isAuthEndpoint(request.path) ||
        request.extra['authRetry'] == true) {
      handler.next(error);
      return;
    }

    try {
      final scope = _scopeForPath(request.path);
      final accessToken = await _refreshAccessTokenFor(scope);
      if (accessToken == null) {
        await clearTokens(
          role: scope == 'owner' ? 'restaurant_owner' : 'customer',
        );
        handler.next(error);
        return;
      }

      request.extra['authRetry'] = true;
      request.headers['Authorization'] = 'Bearer $accessToken';
      final response = await dio.fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (refreshOrRetryError) {
      handler.next(refreshOrRetryError);
    } on FormatException catch (formatError) {
      handler.reject(
        DioException(
          requestOptions: request,
          error: formatError,
          message: formatError.message,
        ),
      );
    }
  }
}
