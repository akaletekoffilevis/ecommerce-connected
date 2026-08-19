import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login({required String username, required String password});
  Future<User> register({
    required String username,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> get isLoggedIn;
}
