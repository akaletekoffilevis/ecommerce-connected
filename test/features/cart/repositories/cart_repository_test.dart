import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ecommerce_connected/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:ecommerce_connected/features/cart/data/models/cart_item_model.dart';
import 'package:ecommerce_connected/features/cart/data/repositories/cart_repository.dart';
import 'package:ecommerce_connected/features/products/domain/entities/product.dart';

class MockCartLocalDataSource extends Mock implements CartLocalDataSource {}

void main() {
  late CartRepository repository;
  late MockCartLocalDataSource mockLocal;

  setUp(() {
    mockLocal = MockCartLocalDataSource();
    repository = CartRepository(mockLocal);
  });

  final product = const Product(
    id: 1,
    title: 'iPhone 15',
    description: 'Smartphone Apple',
    price: 999.99,
    discountPercentage: 10,
    rating: 4.5,
    stock: 50,
    brand: 'Apple',
    category: 'smartphones',
    thumbnail: 'https://example.com/iphone.jpg',
    images: [],
  );

  final cartModel = const CartItemModel(
    productId: 1,
    title: 'iPhone 15',
    price: 999.99,
    discountPercentage: 10,
    thumbnail: 'https://example.com/iphone.jpg',
    quantity: 2,
  );

  group('loadCart', () {
    test('charge les articles depuis le cache Hive', () async {
      when(() => mockLocal.loadCart()).thenAnswer((_) async => [cartModel]);

      final items = await repository.loadCart();

      expect(items, hasLength(1));
      expect(items.first.product.id, 1);
      expect(items.first.quantity, 2);
    });

    test('retourne une liste vide si le cache est vide', () async {
      when(() => mockLocal.loadCart()).thenAnswer((_) async => []);

      final items = await repository.loadCart();

      expect(items, isEmpty);
    });
  });

  group('saveCart', () {
    test('sauvegarde les articles dans le cache Hive', () async {
      when(() => mockLocal.saveCart(any())).thenAnswer((_) async {});

      final items = [
        CartItem(product: product, quantity: 3),
      ];
      await repository.saveCart(items);

      verify(() => mockLocal.saveCart(any())).called(1);
    });
  });

  group('clearCart', () {
    test('vide le cache', () async {
      when(() => mockLocal.clearCart()).thenAnswer((_) async {});

      await repository.clearCart();

      verify(() => mockLocal.clearCart()).called(1);
    });
  });
}
