class CartItemModel {
  final int productId;
  final String title;
  final double price;
  final double discountPercentage;
  final String thumbnail;
  final int quantity;

  const CartItemModel({
    required this.productId,
    required this.title,
    required this.price,
    required this.discountPercentage,
    required this.thumbnail,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] as int,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      thumbnail: json['thumbnail'] as String,
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'discountPercentage': discountPercentage,
      'thumbnail': thumbnail,
      'quantity': quantity,
    };
  }
}