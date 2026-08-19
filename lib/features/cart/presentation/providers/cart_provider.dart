import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cart_item.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/datasources/cart_local_datasource.dart';
import '../../../products/domain/entities/product.dart';

final cartLocalDataSourceProvider = Provider<CartLocalDataSource>((ref) {
  return CartLocalDataSourceImpl();
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(ref.watch(cartLocalDataSourceProvider));
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  final CartRepository _repository;

  CartNotifier(this._repository) : super(const []) {
    _load();
  }

  Future<void> _load() async {
    state = await _repository.loadCart();
  }

  Future<void> addToCart(Product product) async {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final existing = state[index];
      state = [
        ...state.sublist(0, index),
        CartItem(product: product, quantity: existing.quantity + 1),
        ...state.sublist(index + 1),
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
    await _repository.saveCart(state);
  }

  Future<void> removeFromCart(int productId) async {
    state = state.where((item) => item.product.id != productId).toList();
    await _repository.saveCart(state);
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId)
          CartItem(product: item.product, quantity: quantity)
        else
          item,
    ];
    await _repository.saveCart(state);
  }

  Future<void> clearCart() async {
    state = const [];
    await _repository.clearCart();
  }

  int get totalItems => state.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      state.fold(0, (sum, item) => sum + item.totalPrice);
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier(ref.watch(cartRepositoryProvider));
});
