import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBMjq429BA4aYbtTnGpYwh-Vo-XqqTVPhs",
      authDomain: "fashion-store-app-d83b9.firebaseapp.com",
      projectId: "fashion-store-app-d83b9",
      storageBucket: "fashion-store-app-d83b9.firebasestorage.app",
      messagingSenderId: "479598862756",
      appId: "1:479598862756:web:6cd0fec538df0972682131",
    ),
  );
  
  runApp(const MaterialApp(home: FirestoreUpdaterScreen()));
}

class FirestoreUpdaterScreen extends StatefulWidget {
  const FirestoreUpdaterScreen({super.key});

  @override
  State<FirestoreUpdaterScreen> createState() => _FirestoreUpdaterScreenState();
}

class _FirestoreUpdaterScreenState extends State<FirestoreUpdaterScreen> {
  String _status = "Starting auto update...";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      updateFirestore();
    });
  }

  Future<void> updateFirestore() async {
    setState(() {
      _status = "Updating Firestore... Please wait.";
    });

    try {
      final firestore = FirebaseFirestore.instance;
      
      // 1. Delete all existing products where category is 'Women'
      final snapshot = await firestore
          .collection('products')
          .where('category', isEqualTo: 'Women')
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      // 2. Add the new products from the dummy list
      // Note: we can use DatabaseService's list directly since we updated it
      final dbService = DatabaseService();
      final newProductsStream = dbService.getProducts();
      final allDummyProducts = await newProductsStream.first;
      
      for (var product in allDummyProducts) {
        // Here we're saving all dummy products (including the newly added ones)
        // If you only wanted to add the newly added ones, we could filter by ID.
        // We will just upload all of them to ensure Firestore is perfectly in sync with the app.
        await firestore.collection('products').doc(product.id).set(product.toMap());
      }

      setState(() {
        _status = "Success! Removed old Women category dresses and added new products to Firestore.";
      });
      Future.delayed(const Duration(seconds: 2), () {
        exit(0);
      });
    } catch (e) {
      setState(() {
        _status = "Error updating Firestore: \$e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firestore Migration')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: updateFirestore,
              child: const Text('Run Update Script'),
            )
          ],
        ),
      ),
    );
  }
}
