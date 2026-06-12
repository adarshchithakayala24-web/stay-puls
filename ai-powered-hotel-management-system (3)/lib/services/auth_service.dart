import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of current user's system state
  Stream<User?> get userStream => _auth.authStateChanges();

  // Register modern user
  Future<UserModel?> registerWithEmail(String name, String email, String password, String role) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? firebaseUser = credential.user;
      if (firebaseUser != null) {
        UserModel userModel = UserModel(
          uid: firebaseUser.uid,
          name: name,
          email: email,
          role: role,
        );
        // Create matching database record
        await _db.collection('users').doc(firebaseUser.uid).set(userModel.toMap());
        return userModel;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Login
  Future<UserModel?> loginWithEmail(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        DocumentSnapshot doc = await _db.collection('users').doc(credential.user!.uid).get();
        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Password recovery
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
