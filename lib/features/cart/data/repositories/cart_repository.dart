import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

class CartRepository {
  final CartLocalDataSource _localDataSource;

  CartRepository(this._localDataSource);

  Future<List<CartItem>> loadCart() async {
    final models = await _localDataSource.loadCart();
    return models.map((m) => CartItem(
      product: _productFromModel(m),
      quantity: m.quantity,
    )).toList();
  }

  Future<void> saveCart(List<CartItem> items) async {
    final models = items.map((item) => CartItemModel(
      productId: item.product.id,
      title: item.product.title,
      price: item.product.price,
      discountPercentage: item.product.discountPercentage,
      thumbnail: item.product.thumbnail,
      quantity: item.quantity,
    )).toList();
    await _localDataSource.saveCart(models);
  }

  Future<void> clearCart() => _localDataSource.clearCart();

  // Reconstitue un Product minimal à partir du modèle sérialisé.
  Product _productFromModel(CartItemModel m) {
    return Product(
      id: m.productId,
      title: m.title,
      description: '',
      price: m.price,
      discountPercentage: m.discountPercentage,
      rating: 0,
      stock: 0,
      brand: '',
      category: '',
      thumbnail: m.thumbnail,
      images: const [],
    );
  }
}
