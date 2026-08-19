import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ecommerce_connected/core/errors/exceptions.dart';
import 'package:ecommerce_connected/core/network/network_info.dart';
import 'package:ecommerce_connected/features/products/data/datasources/product_local_datasource.dart';
import 'package:ecommerce_connected/features/products/data/datasources/product_remote_datasource.dart';
import 'package:ecommerce_connected/features/products/data/models/product_model.dart';
import 'package:ecommerce_connected/features/products/data/repositories/product_repository_impl.dart';

class MockRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockLocalDataSource extends Mock implements ProductLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late ProductRepositoryImpl repository;
  late MockRemoteDataSource mockRemote;
  late MockLocalDataSource mockLocal;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemote = MockRemoteDataSource();
    mockLocal = MockLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = ProductRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
      networkInfo: mockNetworkInfo,
    );
  });

  final products = [
    const ProductModel(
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
      images: ['https://example.com/iphone1.jpg'],
    ),
    const ProductModel(
      id: 2,
      title: 'Samsung Galaxy S24',
      description: 'Smartphone Samsung',
      price: 899.99,
      discountPercentage: 5,
      rating: 4.3,
      stock: 30,
      brand: 'Samsung',
      category: 'smartphones',
      thumbnail: 'https://example.com/samsung.jpg',
      images: ['https://example.com/samsung1.jpg'],
    ),
  ];

  group('getProducts', () {
    test('retourne les produits depuis le réseau et les met en cache',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.getProducts(limit: 20, skip: 0))
          .thenAnswer((_) async => products);
      when(() => mockLocal.cacheProducts(any(), any()))
          .thenAnswer((_) async {});

      final result = await repository.getProducts();

      expect(result, hasLength(2));
      expect(result.first.title, 'iPhone 15');
      verify(() => mockLocal.cacheProducts(products, 'products_20_0'))
          .called(1);
    });

    test('fallback sur le cache en cas d\'erreur réseau', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.getProducts(limit: 20, skip: 0))
          .thenThrow(const ServerException(message: 'Server error'));
      when(() => mockLocal.getCachedProducts('products_20_0'))
          .thenAnswer((_) async => products);

      final result = await repository.getProducts();

      expect(result, hasLength(2));
    });

    test('utilise le cache quand hors-ligne', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockLocal.getCachedProducts('products_20_0'))
          .thenAnswer((_) async => products);

      final result = await repository.getProducts();

      expect(result, hasLength(2));
      verifyNever(() => mockRemote.getProducts(
          limit: any(named: 'limit'), skip: any(named: 'skip')));
    });

    test('retourne une liste vide quand hors-ligne et pas de cache',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockLocal.getCachedProducts('products_20_0'))
          .thenAnswer((_) async => null);

      final result = await repository.getProducts();

      expect(result, isEmpty);
    });
  });

  group('searchProducts', () {
    test('recherche via le réseau', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.searchProducts('iphone'))
          .thenAnswer((_) async => [products[0]]);

      final result = await repository.searchProducts('iphone');

      expect(result, hasLength(1));
      expect(result.first.title, 'iPhone 15');
    });

    test('retourne vide quand hors-ligne', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.searchProducts('iphone');

      expect(result, isEmpty);
    });
  });
}
