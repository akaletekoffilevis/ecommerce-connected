import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products, String key);
  Future<List<ProductModel>?> getCachedProducts(String key);
  Future<void> cacheCategories(List<String> categories);
  Future<List<String>?> getCachedCategories();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const _boxName = 'products_box';
  static const _categoriesKey = 'categories';

  Future<Box> get _box => Hive.openBox(_boxName);

  @override
  Future<void> cacheProducts(List<ProductModel> products, String key) async {
    final box = await _box;
    final jsonList = products.map((p) => p.toJson()).toList();
    await box.put(key, jsonEncode(jsonList));
  }

  @override
  Future<List<ProductModel>?> getCachedProducts(String key) async {
    final box = await _box;
    final data = box.get(key) as String?;
    if (data == null) return null;
    final list = jsonDecode(data) as List;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheCategories(List<String> categories) async {
    final box = await _box;
    await box.put(_categoriesKey, jsonEncode(categories));
  }

  @override
  Future<List<String>?> getCachedCategories() async {
    final box = await _box;
    final data = box.get(_categoriesKey) as String?;
    if (data == null) return null;
    return (jsonDecode(data) as List).cast<String>();
  }
}
