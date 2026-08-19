import '../../../auth/domain/entities/user.dart';

class UserProfile {
  final User user;
  final int orderCount;

  const UserProfile({required this.user, required this.orderCount});
}
