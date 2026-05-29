// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        // Firestore থেকে data எடுக்க try செய்யுங்கள்
        try {
          return await getUserData(credential.user!.uid);
        } catch (e) {
          // Firestore error ஆனால் basic user return செய்யுங்கள்
          return UserModel(
            id: credential.user!.uid,
            name: credential.user!.displayName ?? email.split('@')[0],
            email: email,
            createdAt: DateTime.now(),
          );
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> register(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        final user = UserModel(
          id: credential.user!.uid,
          name: name,
          email: email,
          createdAt: DateTime.now(),
        );

        // Firestore-ல் save செய்ய try செய்யுங்கள்
        try {
          await _firestore
              .collection('users')
              .doc(credential.user!.uid)
              .set(user.toMap());
        } catch (e) {
          // Firestore error ஆனாலும் user return செய்யுங்கள்
          debugPrint('Firestore save error: $e');
        }

        return user;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    String? phone,
    String? address,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'name': name,
      'phone': phone,
      'address': address,
    });
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
