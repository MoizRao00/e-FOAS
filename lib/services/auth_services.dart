import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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

  Future<UserModel?> getUserData(String uid, {bool isAutoRepair = true}) async {
    final doc = await _firestore
        .collection(AppConstants.colUsers)
        .doc(uid)
        .get();
    
    if (!doc.exists) {
      if (!isAutoRepair) return null;
      
      // Auto-repair: Only for the currently logged in user themselves
      final authUser = _auth.currentUser;
      if (authUser != null && authUser.uid == uid) {
        final newUser = UserModel(
          uid: uid,
          name: authUser.displayName ?? authUser.email?.split('@').first ?? 'Unknown User',
          email: authUser.email ?? '',
          role: AppConstants.roleOfficer,
          department: 'General',
          designation: 'Officer',
          createdAt: DateTime.now(),
        );
        await _firestore.collection(AppConstants.colUsers).doc(uid).set(newUser.toMap());
        return newUser;
      }
      return null;
    }
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> streamUserData(String uid) {
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  /// Called by Admin to create new user accounts without logging out the admin
  Future<void> createUser({
    required String email,
    required String password,
    required String name,
    required String role,
    required String department,
    required String designation,
  }) async {
    // 1. Create a secondary Firebase App instance to handle creation
    // This prevents Firebase from switching the main app's currentUser
    FirebaseApp secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryApp',
      options: Firebase.app().options,
    );

    try {
      // 2. Create the user using the secondary app's Auth instance
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (cred.user == null) return;

      final uid = cred.user!.uid;

      // 3. Save profile to the main Firestore (Firestore is shared)
      final user = UserModel(
        uid: uid,
        name: name,
        email: email.trim(),
        role: role,
        department: department,
        designation: designation,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .set(user.toMap());

      // 4. Sign out from the secondary app only
      await secondaryAuth.signOut();
    } finally {
      // 5. Clean up the secondary app instance
      await secondaryApp.delete();
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String role,
    required String department,
    required String designation,
  }) async {
    await _firestore.collection(AppConstants.colUsers).doc(uid).update({
      'name': name,
      'role': role,
      'department': department,
      'designation': designation,
    });
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection(AppConstants.colUsers).doc(uid).delete();
  }

  Future<List<UserModel>> getAllUsers() async {
    final s = await _firestore.collection(AppConstants.colUsers).get();
    return s.docs.map(UserModel.fromFirestore).toList();
  }
}