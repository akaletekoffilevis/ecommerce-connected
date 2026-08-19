import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({int limit = 20, int skip = 0});
  Future<List<ProductModel>> getProductsByCategory(String category);
  Future<List<String>> getCategories();
  Future<ProductModel?> getProductById(int id);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio _dio;

  ProductRemoteDataSourceImpl(this._dio);

  @override
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response =
          await _dio.get('/products', queryParameters: {'limit': limit, 'skip': skip});
      final data = response.data as Map<String, dynamic>;
      final products = (data['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return products;
    } on DioException catch (e) {
      throw ServerException(
        message: 'Erreur lors du chargement des produits',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final response = await _dio.get('/products/category/$category');
      final data = response.data as Map<String, dynamic>;
      final products = (data['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return products;
    } on DioException catch (e) {
      throw ServerException(
        message: 'Erreur lors du chargement de la catégorie',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('/products/category-list');
      return (response.data as List).cast<String>();
    } on DioException catch (e) {
      throw ServerException(
        message: 'Erreur lors du chargement des catégories',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<ProductModel?> getProductById(int id) async {
    try {
      final response = await _dio.get('/products/$id');
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw ServerException(
        message: 'Erreur lors du chargement du produit',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await _dio.get('/products/search', queryParameters: {'q': query});
      final data = response.data as Map<String, dynamic>;
      final products = (data['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return products;
    } on DioException catch (e) {
      throw ServerException(
        message: 'Erreur lors de la recherche',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
