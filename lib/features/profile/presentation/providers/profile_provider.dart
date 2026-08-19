import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(authRepositoryProvider));
});

final profileProvider = FutureProvider<UserProfile?>((ref) {
  ref.watch(authProvider);
  return ref.watch(profileRepositoryProvider).getProfile();
});
