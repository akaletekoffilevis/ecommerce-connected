import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  });

  Future<AuthResponseModel> register({
    required String username,
    required String email,
    required String password,
  });

  Future<void> logout({required String refreshToken});

  Future<UserModel> getCurrentUser({required int userId});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );
      return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Échec de la connexion',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<AuthResponseModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/users/add',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );
      final data = response.data as Map<String, dynamic>;
      return AuthResponseModel.fromJson({
        ...data,
        'accessToken': 'dummy-access-token',
        'refreshToken': 'dummy-refresh-token',
        'expiresIn': 3600,
      });
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? "Échec de l'inscription",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
    } on DioException {
      // Logout est best-effort.
    }
  }

  @override
  Future<UserModel> getCurrentUser({required int userId}) async {
    try {
      final response = await _dio.get('/users/$userId');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Erreur lors du chargement',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
