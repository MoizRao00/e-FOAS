import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth      = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(), password: password,
    );
    if (cred.user == null) return null;
    return getUserData(cred.user!.uid);
  }

  Future<UserModel?> getUserData(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.colUsers)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  /// Called by Admin to create new user accounts
  Future<UserModel> createUser({
    required String email,
    required String password,
    required String name,
    required String role,
    required String department,
    required String designation,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password,
    );
    final user = UserModel(
      uid: cred.user!.uid,
      name: name, email: email.trim(),
      role: role, department: department,
      designation: designation, createdAt: DateTime.now(),
    );
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .set(user.toMap());
    return user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<List<UserModel>> getAllUsers() async {
    final s = await _firestore.collection(AppConstants.colUsers).get();
    return s.docs.map(UserModel.fromFirestore).toList();
  }
}