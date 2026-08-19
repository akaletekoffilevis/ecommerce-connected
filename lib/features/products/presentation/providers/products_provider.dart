import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../../../core/providers/infrastructure_providers.dart';

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((ref) {
  final dio = ref.watch(apiClientProvider).dio;
  return ProductRemoteDataSourceImpl(dio);
});

final productLocalDataSourceProvider = Provider<ProductLocalDataSource>((ref) {
  return ProductLocalDataSourceImpl();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    remoteDataSource: ref.watch(productRemoteDataSourceProvider),
    localDataSource: ref.watch(productLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

enum ProductsStatus { initial, loading, loaded, error }

class ProductsState {
  final ProductsStatus status;
  final List<Product> products;
  final String? errorMessage;
  final bool hasMore;

  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.errorMessage,
    this.hasMore = true,
  });

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    String? errorMessage,
    bool? hasMore,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ProductsNotifier extends StateNotifier<ProductsState> {
  final ProductRepository _repository;
  int _skip = 0;
  static const _limit = 20;

  ProductsNotifier(this._repository) : super(const ProductsState()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = state.copyWith(status: ProductsStatus.loading);
    try {
      _skip = 0;
      final products = await _repository.getProducts(limit: _limit, skip: 0);
      state = ProductsState(
        status: ProductsStatus.loaded,
        products: products,
        hasMore: products.length >= _limit,
      );
    } catch (e) {
      state = ProductsState(
        status: ProductsStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore) return;
    _skip += _limit;
    try {
      final moreProducts =
          await _repository.getProducts(limit: _limit, skip: _skip);
      state = state.copyWith(
        products: [...state.products, ...moreProducts],
        hasMore: moreProducts.length >= _limit,
      );
    } catch (e) {
      _skip -= _limit;
    }
  }

  Future<void> refresh() => loadProducts();
}

final productsProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
  return ProductsNotifier(ref.watch(productRepositoryProvider));
});

final categoriesProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(productRepositoryProvider).getCategories();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  return ref.watch(productRepositoryProvider).searchProducts(query);
});
