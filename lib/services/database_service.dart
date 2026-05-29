// lib/services/database_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/cart_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ProductModel>> getProducts({String? category}) {
    Query query = _firestore.collection('products');
    
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    
    return query.snapshots().map((snapshot) {
      debugPrint('Firestore snapshot: ${snapshot.docs.length} products found');
      return snapshot.docs
          .map((doc) {
            debugPrint('Processing product: ${doc.id}');
            return ProductModel.fromFirestore(doc);
          })
          .toList();
    }).handleError((error, stackTrace) {
      debugPrint('Error fetching products: $error');
      debugPrint('Stack trace: $stackTrace');
    });
  }

  Stream<List<ProductModel>> getFeaturedProducts() {
    return _firestore
        .collection('products')
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      debugPrint('Featured products snapshot: ${snapshot.docs.length} found');
      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    }).handleError((error, stackTrace) {
      debugPrint('Error fetching featured products: $error');
      debugPrint('Stack trace: $stackTrace');
    });
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final snapshot = await _firestore
        .collection('products')
        .get();
    
    final allProducts = snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList();
    
    return allProducts.where((p) =>
      p.name.toLowerCase().contains(query.toLowerCase()) ||
      p.category.toLowerCase().contains(query.toLowerCase())).toList();
  }

  Future<void> placeOrder({
    required String userId,
    required List<CartItem> items,
    required double totalPrice,
    required String deliveryAddress,
  }) async {
    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      items: items,
      totalPrice: totalPrice,
      status: 'pending',
      deliveryAddress: deliveryAddress,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('orders')
        .doc(order.id)
        .set(order.toMap());
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    });
  }
}
