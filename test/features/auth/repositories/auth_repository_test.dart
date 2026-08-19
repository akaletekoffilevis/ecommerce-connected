import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ecommerce_connected/core/errors/exceptions.dart';
import 'package:ecommerce_connected/core/network/token_storage.dart';
import 'package:ecommerce_connected/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:ecommerce_connected/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ecommerce_connected/features/auth/data/models/auth_response_model.dart';
import 'package:ecommerce_connected/features/auth/data/models/user_model.dart';
import 'package:ecommerce_connected/features/auth/data/repositories/auth_repository_impl.dart';

class MockRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockAuthResponse extends Mock implements AuthResponseModel {}

class MockUserModel extends Mock implements UserModel {}

void main() {
  late AuthRepositoryImpl repository;
  late MockRemoteDataSource mockRemote;
  late MockLocalDataSource mockLocal;
  late MockTokenStorage mockTokenStorage;

  setUp(() {
    mockRemote = MockRemoteDataSource();
    mockLocal = MockLocalDataSource();
    mockTokenStorage = MockTokenStorage();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
      tokenStorage: mockTokenStorage,
    );
  });

  final authResponse = AuthResponseModel(
    accessToken: 'access_token',
    refreshToken: 'refresh_token',
    expiresIn: 3600,
    id: 1,
    username: 'emilys',
    email: 'emily@test.com',
    firstName: 'Emily',
    lastName: 'Jones',
    gender: 'female',
    image: 'https://example.com/image.jpg',
  );

  final user = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily@test.com',
    firstName: 'Emily',
    lastName: 'Jones',
    gender: 'female',
    image: 'https://example.com/image.jpg',
  );

  group('login', () {
    test('connecte et sauvegarde les tokens + cache l\'utilisateur', () async {
      when(() => mockRemote.login(
            username: 'emilys',
            password: 'emilyspass',
          )).thenAnswer((_) async => authResponse);
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});
      when(() => mockLocal.cacheUser(any())).thenAnswer((_) async {});
      when(() => mockLocal.saveUserId(any())).thenAnswer((_) async {});

      final result = await repository.login(
        username: 'emilys',
        password: 'emilyspass',
      );

      expect(result.username, 'emilys');
      expect(result.email, 'emily@test.com');
      verify(() => mockTokenStorage.saveTokens(
            accessToken: 'access_token',
            refreshToken: 'refresh_token',
          )).called(1);
      verify(() => mockLocal.cacheUser(any())).called(1);
    });

    test('propage l\'erreur du remote datasource', () async {
      when(() => mockRemote.login(
            username: 'wrong',
            password: 'wrong',
          )).thenThrow(const ServerException(
        message: 'Invalid credentials',
        statusCode: 401,
      ));

      expect(
        () => repository.login(username: 'wrong', password: 'wrong'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('logout', () {
    test('supprime les tokens et le cache', () async {
      when(() => mockTokenStorage.refreshToken)
          .thenAnswer((_) async => 'refresh_token');
      when(() => mockRemote.logout(refreshToken: 'refresh_token'))
          .thenAnswer((_) async {});
      when(() => mockTokenStorage.clearAll()).thenAnswer((_) async {});
      when(() => mockLocal.clearUser()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => mockTokenStorage.clearAll()).called(1);
      verify(() => mockLocal.clearUser()).called(1);
    });
  });

  group('getCurrentUser', () {
    test('retourne l\'utilisateur distant et le met en cache', () async {
      when(() => mockLocal.getUserId()).thenAnswer((_) async => 1);
      when(() => mockRemote.getCurrentUser(userId: 1))
          .thenAnswer((_) async => user);
      when(() => mockLocal.cacheUser(any())).thenAnswer((_) async {});

      final result = await repository.getCurrentUser();

      expect(result, isNotNull);
      expect(result!.username, 'emilys');
      verify(() => mockLocal.cacheUser(user)).called(1);
    });

    test('fallback sur le cache si le remote échoue', () async {
      when(() => mockLocal.getUserId()).thenAnswer((_) async => 1);
      when(() => mockRemote.getCurrentUser(userId: 1))
          .thenThrow(const ServerException(message: 'Network error'));
      when(() => mockLocal.getCachedUser()).thenAnswer((_) async => user);

      final result = await repository.getCurrentUser();

      expect(result, isNotNull);
      expect(result!.username, 'emilys');
    });

    test('retourne null si pas d\'ID sauvegardé', () async {
      when(() => mockLocal.getUserId()).thenAnswer((_) async => null);

      final result = await repository.getCurrentUser();

      expect(result, isNull);
    });
  });
}
