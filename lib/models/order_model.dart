// lib/models/order_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double totalPrice;
  final String status;
  final String deliveryAddress;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.deliveryAddress,
    required this.createdAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Parse items from Firestore
    List<CartItem> parsedItems = [];
    if (data['items'] != null) {
      parsedItems = (data['items'] as List)
          .map((item) => CartItem.fromMap(item as Map<String, dynamic>))
          .toList();
    }
    
    // Handle createdAt - Timestamp or String
    DateTime createdAtDate;
    final createdAtField = data['createdAt'];
    if (createdAtField is Timestamp) {
      createdAtDate = createdAtField.toDate();
    } else if (createdAtField is String) {
      createdAtDate = DateTime.tryParse(createdAtField) ?? DateTime.now();
    } else {
      createdAtDate = DateTime.now();
    }
    
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: parsedItems,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      deliveryAddress: data['deliveryAddress'] ?? '',
      createdAt: createdAtDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
      'status': status,
      'deliveryAddress': deliveryAddress,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
