import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({int limit = 20, int skip = 0});
  Future<List<Product>> getProductsByCategory(String category);
  Future<List<String>> getCategories();
  Future<Product?> getProductById(int id);
  Future<List<Product>> searchProducts(String query);
}
