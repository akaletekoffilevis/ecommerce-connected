import 'package:ecommerce_connected/core/network/token_storage.dart';

import '../../../../core/errors/exceptions.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required TokenStorage tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _tokenStorage = tokenStorage;

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    final authResponse = await _remoteDataSource.login(
      username: username,
      password: password,
    );

    await _tokenStorage.saveTokens(
      accessToken: authResponse.accessToken,
      refreshToken: authResponse.refreshToken,
    );

    final user = UserModel(
      id: authResponse.id,
      username: authResponse.username,
      email: authResponse.email,
      firstName: authResponse.firstName,
      lastName: authResponse.lastName,
      gender: authResponse.gender,
      image: authResponse.image,
    );

    await _localDataSource.cacheUser(user);
    await _localDataSource.saveUserId(authResponse.id);

    return user;
  }

  @override
  Future<User> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final authResponse = await _remoteDataSource.register(
      username: username,
      email: email,
      password: password,
    );

    await _tokenStorage.saveTokens(
      accessToken: authResponse.accessToken,
      refreshToken: authResponse.refreshToken,
    );

    final user = UserModel(
      id: authResponse.id,
      username: authResponse.username,
      email: authResponse.email,
      firstName: authResponse.firstName,
      lastName: authResponse.lastName,
      gender: authResponse.gender,
      image: authResponse.image,
    );

    await _localDataSource.cacheUser(user);
    await _localDataSource.saveUserId(authResponse.id);

    return user;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokenStorage.refreshToken;
    if (refreshToken != null) {
      await _remoteDataSource.logout(refreshToken: refreshToken);
    }
    await _tokenStorage.clearAll();
    await _localDataSource.clearUser();
  }

  @override
  Future<User?> getCurrentUser() async {
    final userId = await _localDataSource.getUserId();
    if (userId == null) return null;

    try {
      final user = await _remoteDataSource.getCurrentUser(userId: userId);
      await _localDataSource.cacheUser(user);
      return user;
    } on ServerException {
      return _localDataSource.getCachedUser();
    }
  }

  @override
  Future<bool> get isLoggedIn async {
    final token = await _tokenStorage.accessToken;
    return token != null;
  }
}
