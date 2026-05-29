// lib/screens/admin/upload_products_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class UploadProductsScreen extends StatefulWidget {
  const UploadProductsScreen({super.key});

  @override
  State<UploadProductsScreen> createState() => _UploadProductsScreenState();
}

class _UploadProductsScreenState extends State<UploadProductsScreen> {
  bool _isUploading = false;
  String _status = 'Ready to upload products';
  List<String> _logs = [];

  void _addLog(String message) {
    setState(() {
      _logs.add(message);
    });
    print(message);
  }

  Future<void> _uploadProducts() async {
    setState(() {
      _isUploading = true;
      _status = 'Starting upload...';
      _logs = [];
    });

    try {
      final firestore = FirebaseFirestore.instance;
      _addLog('✅ Firebase initialized');
      _addLog('📦 Project: ${Firebase.app().options.projectId}');

      // Delete existing products
      _addLog('🗑️  Deleting existing products...');
      final existingProducts = await firestore.collection('products').get();
      for (var doc in existingProducts.docs) {
        await doc.reference.delete();
        _addLog('   Deleted: ${doc.id}');
      }
      _addLog('✅ Deleted ${existingProducts.docs.length} existing products');

      // Define new products
      final products = [
        // Women's Products
        {
          'id': 'w1',
          'name': 'Vibrant Statement Dresses',
          'price': 145.00,
          'description': 'Bold and vibrant dresses designed to make a statement at any social gathering.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/31094913/pexels-photo-31094913.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.5,
          'isFeatured': true,
          'sizes': ['S', 'M', 'L'],
          'colors': ['Vibrant', 'Multi'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'w2',
          'name': 'Classic Evening Silhouette',
          'price': 220.00,
          'description': 'A timeless evening dress with an elegant drape, perfect for formal occasions.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/14801160/pexels-photo-14801160.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.8,
          'isFeatured': true,
          'sizes': ['XS', 'S', 'M', 'L'],
          'colors': ['Black'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'w3',
          'name': 'Sapphire Blue Sundress',
          'price': 85.50,
          'description': 'A fashionable and breezy blue dress suitable for daytime outings and summer weather.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/10324427/pexels-photo-10324427.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.4,
          'isFeatured': true,
          'sizes': ['S', 'M', 'L', 'XL'],
          'colors': ['Blue'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'w4',
          'name': 'Modern Minimalist Gowns',
          'price': 195.00,
          'description': 'Sleek, modern gowns with a minimalist aesthetic for a highly sophisticated look.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/4295842/pexels-photo-4295842.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.3,
          'isFeatured': false,
          'sizes': ['S', 'M'],
          'colors': ['Neutral'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'w5',
          'name': 'Midnight Blue Velvet Dress',
          'price': 175.00,
          'description': 'An elegant dark blue dress featuring rich textures and a flattering portrait neckline.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/28698708/pexels-photo-28698708.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.6,
          'isFeatured': true,
          'sizes': ['M', 'L', 'XL'],
          'colors': ['Midnight Blue'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'w6',
          'name': 'Milan Gallery Pink Couture',
          'price': 310.00,
          'description': 'A high-fashion pink couture dress inspired by European gallery elegance.',
          'category': 'Women',
          'imageUrl': 'https://images.pexels.com/photos/31969033/pexels-photo-31969033.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.9,
          'isFeatured': true,
          'sizes': ['XS', 'S', 'M'],
          'colors': ['Pink'],
          'createdAt': DateTime.now(),
        },
        // Men's Products
        {
          'id': 'm1',
          'name': 'Classic Checkered Tailored Vest',
          'price': 65.00,
          'description': 'A sharp, classic checkered vest that adds a layer of sophistication to any formal outfit.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/3771317/pexels-photo-3771317.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.5,
          'isFeatured': true,
          'sizes': ['S', 'M', 'L', 'XL'],
          'colors': ['Checkered', 'Multi'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'm2',
          'name': 'Silver Cufflinks & Navy Shirt Set',
          'price': 45.00,
          'description': 'Elegant silver cufflinks paired perfectly against a rich navy blue dress shirt for a polished look.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/17076311/pexels-photo-17076311.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.3,
          'isFeatured': false,
          'sizes': ['One Size'],
          'colors': ['Navy', 'Silver'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'm3',
          'name': 'Premium Silver Wristwatch',
          'price': 150.00,
          'description': 'A minimalist, premium silver timepiece that complements tailored suits and business attire.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/8257325/pexels-photo-8257325.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.7,
          'isFeatured': true,
          'sizes': ['One Size'],
          'colors': ['Silver'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'm4',
          'name': 'Classic Leather Oxford Shoes',
          'price': 120.00,
          'description': 'Timeless leather dress shoes designed for comfort and professional elegance.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/2897533/pexels-photo-2897533.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.6,
          'isFeatured': true,
          'sizes': ['US 8', 'US 9', 'US 10', 'US 11'],
          'colors': ['Black', 'Brown'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'm5',
          'name': 'Tailored Chino Trousers Collection',
          'price': 55.00,
          'description': 'Versatile and comfortable tailored chinos, perfect for smart-casual office days or weekend wear.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/11176394/pexels-photo-11176394.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.2,
          'isFeatured': false,
          'sizes': ['30x32', '32x32', '34x32', '36x32'],
          'colors': ['Beige', 'Navy', 'Khaki'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'm6',
          'name': 'Modern Urban Overcoat',
          'price': 185.00,
          'description': 'A sleek, structured overcoat that provides excellent warmth while maintaining a modern silhouette.',
          'category': 'Men',
          'imageUrl': 'https://images.pexels.com/photos/16219794/pexels-photo-16219794.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.8,
          'isFeatured': true,
          'sizes': ['M', 'L', 'XL'],
          'colors': ['Grey', 'Black'],
          'createdAt': DateTime.now(),
        },
        // Kids' Products
        {
          'id': 'k1',
          'name': 'Classic Denim Jumpers',
          'price': 35.00,
          'description': 'Durable and comfortable denim overalls, perfect for active toddlers and playtime.',
          'category': 'Kids',
          'imageUrl': 'https://images.pexels.com/photos/4048011/pexels-photo-4048011.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.4,
          'isFeatured': true,
          'sizes': ['2T', '3T', '4T', '5T'],
          'colors': ['Blue', 'Denim'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'k2',
          'name': 'Vibrant Red Party Dress',
          'price': 42.00,
          'description': 'A bright and cheerful red dress with a beautiful silhouette for special occasions.',
          'category': 'Kids',
          'imageUrl': 'https://images.pexels.com/photos/2835723/pexels-photo-2835723.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.6,
          'isFeatured': true,
          'sizes': ['4', '5', '6', '7'],
          'colors': ['Red'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'k3',
          'name': 'Retro Polka Dot Dress',
          'price': 38.50,
          'description': 'A fun and classic black-and-white polka dot dress that is lightweight and breathable.',
          'category': 'Kids',
          'imageUrl': 'https://images.pexels.com/photos/9998353/pexels-photo-9998353.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.3,
          'isFeatured': false,
          'sizes': ['3T', '4T', '5T', '6'],
          'colors': ['Black', 'White'],
          'createdAt': DateTime.now(),
        },
        {
          'id': 'k4',
          'name': 'Casual Outfit & Hairband Set',
          'price': 29.00,
          'description': 'A stylish and comfortable everyday outfit that comes complete with a matching hairband.',
          'category': 'Kids',
          'imageUrl': 'https://images.pexels.com/photos/18833104/pexels-photo-18833104.jpeg?auto=compress&cs=tinysrgb&w=800',
          'rating': 4.1,
          'isFeatured': false,
          'sizes': ['5', '6', '8', '10'],
          'colors': ['Multi'],
          'createdAt': DateTime.now(),
        },
      ];

      // Upload new products
      _addLog('📦 Uploading new products...');
      int successCount = 0;
      int failCount = 0;

      for (var product in products) {
        try {
          await firestore.collection('products').doc(product['id'] as String).set(product);
          _addLog('✅ Added: ${product['name']} (${product['category']})');
          successCount++;
        } catch (e) {
          _addLog('❌ Failed to add ${product['name']}: $e');
          failCount++;
        }
      }

      _addLog('📊 Summary: $successCount successful, $failCount failed');

      // Verify upload
      final finalProducts = await firestore.collection('products').get();
      _addLog('🔍 Verification: ${finalProducts.docs.length} products now in Firestore');

      setState(() {
        _status = '✅ Upload completed!';
        _isUploading = false;
      });

    } catch (e) {
      _addLog('❌ Error: $e');
      setState(() {
        _status = '❌ Upload failed: $e';
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Products to Firestore'),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _status,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isUploading ? null : _uploadProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: _isUploading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Upload Products', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
            const Text(
              'Upload Logs:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[100],
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        _logs[index],
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
