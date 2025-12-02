// lib/services/firebase_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Global constants for Firestore paths
const String APP_ID =
    'default-app-id'; // <-- consider setting your actual app id here
const String USER_PROFILE_COLLECTION = 'user_profile';

class FirebaseService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Expose currentUser for convenience
  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  DocumentReference _getUserProfileRef(String userId) {
    return _firestore
        .collection('artifacts')
        .doc(APP_ID)
        .collection('users')
        .doc(userId)
        .collection(USER_PROFILE_COLLECTION)
        .doc(userId);
  }

  /// Register user: create auth account AND write profile to Firestore.
  /// Returns null on success, otherwise returns an error message string.
  Future<String?> registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    UserCredential? credential;
    try {
      // 1) Create auth user
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final userId = credential.user!.uid;

      // 2) Write to Firestore
      await _getUserProfileRef(userId).set({
        'name': fullName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      notifyListeners();
      return null; // success
    } on FirebaseAuthException catch (e) {
      // Auth-level errors (email in use, weak password, invalid email)
      return _getAuthErrorMessage(e.code);
    } on FirebaseException catch (e) {
      // Firestore-specific exception (permissions, network, etc.)
      // If auth user was already created but Firestore failed, try to rollback
      if (credential != null && credential.user != null) {
        try {
          await credential.user!.delete();
        } catch (deleteErr) {
          // ignore delete error but print it for debugging
          debugPrint(
              'Failed to rollback user after Firestore error: $deleteErr');
        }
      }
      return 'Firestore error: ${e.message ?? e.code}';
    } catch (e) {
      // Generic fallback: attempt rollback if needed
      if (credential != null && credential.user != null) {
        try {
          await credential.user!.delete();
        } catch (_) {}
      }
      return 'Unexpected registration error: ${e.toString()}';
    }
  }

  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _getAuthErrorMessage(e.code);
    } catch (e) {
      return 'An unexpected login error occurred: ${e.toString()}';
    }
  }

  Future<void> signOutUser() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<String?> fetchUserName(String userId) async {
    try {
      DocumentSnapshot doc = await _getUserProfileRef(userId).get();
      if (doc.exists && doc.data() is Map<String, dynamic>) {
        final data = doc.data() as Map<String, dynamic>;
        return data['name'] as String?;
      }
      return 'Safety User';
    } catch (e) {
      debugPrint('Error fetching user name: $e');
      return 'Safety User';
    }
  }

  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'invalid-email':
        return 'The email address is not valid.';
      default:
        return 'An unexpected authentication error occurred. ($errorCode)';
    }
  }
}
