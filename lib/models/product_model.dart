// lib/models/product_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final double rating;
  final List<String> sizes;
  final List<String> colors;
  final bool isFeatured;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.sizes,
    required this.colors,
    required this.isFeatured,
    required this.createdAt,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // ✅ createdAt — Timestamp அல்லது String இரண்டும் handle செய்யும்
    DateTime createdAtDate;
    final createdAtField = data['createdAt'];
    if (createdAtField is Timestamp) {
      createdAtDate = createdAtField.toDate();
    } else if (createdAtField is String) {
      createdAtDate = DateTime.tryParse(createdAtField) ?? DateTime.now();
    } else {
      createdAtDate = DateTime.now();
    }

    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      isFeatured: data['isFeatured'] ?? false,
      createdAt: createdAtDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'rating': rating,
      'sizes': sizes,
      'colors': colors,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
