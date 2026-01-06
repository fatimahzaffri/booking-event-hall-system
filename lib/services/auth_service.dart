import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // UPDATED: Now accepts 3 arguments instead of 2
  Future<User?> registerWithEmail(String email, String password, String name) async {
    try {
      // 1. Create the user in Firebase Authentication
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
      );

      User? user = result.user;

      // 2. Save the Name and Role to Cloud Firestore
      if (user != null) {
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'role': 'user', // Default role for new signups
          'createdAt': DateTime.now(),
        });
      }

      return user;
    } catch (e) {
      print("Error in registration: $e");
      return null;
    }
  }

  // Add a helper for Login too, so we can fetch the name later
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password
      );
      return result.user;
    } catch (e) {
      print("Error in login: $e");
      return null;
    }
  }
}