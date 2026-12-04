import 'package:dio/dio.dart';

import 'api_client.dart';
import 'auth_api_service.dart';

class UserApiService {
  UserApiService._();

  static final instance = UserApiService._();

  final ApiClient _api = ApiClient.instance;

  Future<ApiUser> fetchCurrentUser() async {
    try {
      final response = await _api.dio.get<dynamic>('users/me');
      return _parseUser(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<ApiUser> updateCurrentUser({
    required String fullName,
    required String email,
    required String profileImageUrl,
  }) async {
    try {
      final response = await _api.dio.put<dynamic>(
        'users/me',
        data: {
          'fullName': fullName,
          'email': email,
          'profileImageUrl': profileImageUrl,
        },
      );
      return _parseUser(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _api.dio.patch<void>(
        'users/me/password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  ApiUser _parseUser(dynamic response) {
    if (response is! Map || response['user'] is! Map) {
      throw const FormatException('The user response is invalid.');
    }
    return ApiUser.fromJson(response['user'] as Map);
  }
}
