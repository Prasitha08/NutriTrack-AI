
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current User
  User? get currentUser => _auth.currentUser;

  // LOGIN
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Login Failed";
    } catch (e) {
      return e.toString();
    }
  }

  // REGISTER
  Future<String> register({
    required String name,
    required String email,
    required String password,
    required int age,
    required double height,
    required double weight,
    required String gender,
    required String goal,
  }) async {
    try {
      // Create Firebase account
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = UserModel(
        uid: userCredential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        age: age,
        height: height,
        weight: weight,
        gender: gender,
        goal: goal,
      );

      // Save user information in Firestore
      await _firestore
          .collection("users")
          .doc(user.uid)
          .set(user.toMap());

      // Sign out after registration.
      // User must manually log in.
      await _auth.signOut();

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Registration Failed";
    } catch (e) {
      return "Registration Failed: $e";
    }
  }

  // GET USER DATA
  Future<UserModel?> getUserData() async {
    try {
      if (currentUser == null) return null;

      DocumentSnapshot doc = await _firestore
          .collection("users")
          .doc(currentUser!.uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(
          doc.data() as Map<String, dynamic>,
        );
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  // FORGOT PASSWORD
  Future<void> resetPassword({
    required String email,
  }) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
