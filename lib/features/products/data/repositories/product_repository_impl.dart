import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<List<Product>> getProducts({int limit = 20, int skip = 0}) async {
    final cacheKey = 'products_${limit}_$skip';

    if (await _networkInfo.isConnected) {
      try {
        final products =
            await _remoteDataSource.getProducts(limit: limit, skip: skip);
        await _localDataSource.cacheProducts(products, cacheKey);
        return products;
      } on ServerException {
        // En cas d'erreur serveur, fallback sur le cache.
        final cached = await _localDataSource.getCachedProducts(cacheKey);
        return cached ?? <Product>[];
      }
    } else {
      // Mode hors-ligne : cache uniquement.
      final cached = await _localDataSource.getCachedProducts(cacheKey);
      return cached ?? <Product>[];
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    final cacheKey = 'category_$category';

    if (await _networkInfo.isConnected) {
      try {
        final products =
            await _remoteDataSource.getProductsByCategory(category);
        await _localDataSource.cacheProducts(products, cacheKey);
        return products;
      } on ServerException {
        final cached = await _localDataSource.getCachedProducts(cacheKey);
        return cached ?? <Product>[];
      }
    } else {
      final cached = await _localDataSource.getCachedProducts(cacheKey);
      return cached ?? <Product>[];
    }
  }

  @override
  Future<List<String>> getCategories() async {
    if (await _networkInfo.isConnected) {
      try {
        final categories = await _remoteDataSource.getCategories();
        await _localDataSource.cacheCategories(categories);
        return categories;
      } on ServerException {
        final cached = await _localDataSource.getCachedCategories();
        return cached ?? <String>[];
      }
    } else {
      final cached = await _localDataSource.getCachedCategories();
      return cached ?? <String>[];
    }
  }

  @override
  Future<Product?> getProductById(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        return await _remoteDataSource.getProductById(id);
      } on ServerException {
        return null;
      }
    } else {
      return null;
    }
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    if (await _networkInfo.isConnected) {
      try {
        return await _remoteDataSource.searchProducts(query);
      } on ServerException {
        return [];
      }
    } else {
      return [];
    }
  }
}
