import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/profile.dart';

class ProfileRepository {
  final AuthRepository _authRepository;

  ProfileRepository(this._authRepository);

  Future<UserProfile?> getProfile() async {
    final user = await _authRepository.getCurrentUser();
    if (user == null) return null;
    return UserProfile(user: user, orderCount: 12);
  }
}
