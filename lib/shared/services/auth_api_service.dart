import 'package:dio/dio.dart';

import 'api_client.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) {
      return ApiException(data['error'] as String);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const ApiException(
        'Could not reach YO Deliver. Check the connection and try again.',
      );
    }
    return const ApiException('The request could not be completed.');
  }
}

class ApiUser {
  const ApiUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.roles,
    this.email,
    this.profileImageUrl,
    this.accountStatus,
  });

  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final String? profileImageUrl;
  final String? accountStatus;
  final List<String> roles;

  factory ApiUser.fromJson(Map<dynamic, dynamic> json) {
    final rolesValue = json['roles'];
    if (json['id'] == null ||
        json['fullName'] is! String ||
        json['phone'] is! String ||
        rolesValue is! List ||
        rolesValue.any((role) => role is! String)) {
      throw const FormatException('The user response is invalid.');
    }
    return ApiUser(
      id: json['id'].toString(),
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] is String ? json['email'] as String : null,
      profileImageUrl: json['profileImageUrl'] is String
          ? json['profileImageUrl'] as String
          : null,
      accountStatus: json['accountStatus'] is String
          ? json['accountStatus'] as String
          : null,
      roles: List<String>.unmodifiable(rolesValue.cast<String>()),
    );
  }
}

class AuthApiService {
  AuthApiService._();

  static final instance = AuthApiService._();

  final ApiClient _api = ApiClient.instance;

  Future<ApiUser> registerCustomer({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    try {
      final response = await _api.dio.post<dynamic>(
        'auth/register',
        data: {
          'fullName': fullName,
          'phone': phone,
          if (email != null && email.isNotEmpty) 'email': email,
          'password': password,
        },
      );
      return await _parseAuthResponse(response.data, role: 'customer');
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<ApiUser> login({
    required String phone,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _api.dio.post<dynamic>(
        role == 'restaurant_owner' ? 'owner/auth/login' : 'auth/login',
        data: {'phone': phone, 'password': password, 'role': role},
      );
      return await _parseAuthResponse(response.data, role: role);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> logout({String role = 'customer'}) async {
    try {
      await _api.dio.post<void>(
        role == 'restaurant_owner' ? 'owner/auth/logout' : 'auth/logout',
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } finally {
      await _api.clearTokens(role: role);
    }
  }

  Future<ApiUser> _parseAuthResponse(
    dynamic response, {
    required String role,
  }) async {
    if (response is! Map ||
        response['accessToken'] is! String ||
        response['refreshToken'] is! String ||
        response['user'] is! Map) {
      throw const FormatException('The authentication response is invalid.');
    }
    final user = ApiUser.fromJson(response['user'] as Map);
    await _api.saveTokens(
      role: role,
      accessToken: response['accessToken'] as String,
      refreshToken: response['refreshToken'] as String,
    );
    return user;
  }
}
