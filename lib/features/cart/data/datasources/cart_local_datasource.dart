import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<void> saveCart(List<CartItemModel> items);
  Future<List<CartItemModel>> loadCart();
  Future<void> clearCart();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  static const _boxName = 'cart_box';
  static const _cartKey = 'cart_items';

  Future<Box> get _box => Hive.openBox(_boxName);

  @override
  Future<void> saveCart(List<CartItemModel> items) async {
    final box = await _box;
    final jsonList = items.map((item) => item.toJson()).toList();
    await box.put(_cartKey, jsonEncode(jsonList));
  }

  @override
  Future<List<CartItemModel>> loadCart() async {
    final box = await _box;
    final data = box.get(_cartKey) as String?;
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> clearCart() async {
    final box = await _box;
    await box.delete(_cartKey);
  }
}
