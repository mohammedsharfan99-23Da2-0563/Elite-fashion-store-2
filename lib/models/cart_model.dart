// lib/models/cart_model.dart
import 'product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  final String? selectedSize;
  final String? selectedColor;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize,
    this.selectedColor,
  });

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productPrice': product.price,
      'productImage': product.imageUrl,
      'quantity': quantity,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: ProductModel(
        id: map['productId'] ?? '',
        name: map['productName'] ?? '',
        description: '',
        price: (map['productPrice'] ?? 0).toDouble(),
        category: '',
        imageUrl: map['productImage'] ?? '',
        rating: 0.0,
        sizes: [],
        colors: [],
        isFeatured: false,
        createdAt: DateTime.now(),
      ),
      quantity: map['quantity'] ?? 1,
      selectedSize: map['selectedSize'],
      selectedColor: map['selectedColor'],
    );
  }
}
