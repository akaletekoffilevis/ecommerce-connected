import 'package:hive_flutter/hive_flutter.dart';

import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearUser();
  Future<void> saveUserId(int id);
  Future<int?> getUserId();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _boxName = 'auth_box';
  static const _userKey = 'current_user';
  static const _userIdKey = 'user_id';

  Future<Box> get _box => Hive.openBox(_boxName);

  @override
  Future<void> cacheUser(UserModel user) async {
    final box = await _box;
    await box.put(_userKey, user.toJson());
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final box = await _box;
    final data = box.get(_userKey);
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<void> clearUser() async {
    final box = await _box;
    await box.delete(_userKey);
    await box.delete(_userIdKey);
  }

  @override
  Future<void> saveUserId(int id) async {
    final box = await _box;
    await box.put(_userIdKey, id);
  }

  @override
  Future<int?> getUserId() async {
    final box = await _box;
    return box.get(_userIdKey) as int?;
  }
}
