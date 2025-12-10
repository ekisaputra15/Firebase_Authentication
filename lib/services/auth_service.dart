import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:news_portal_app/models/user.dart';

class AuthService {
  final _auth = fb.FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  AuthService();

  /// Stream of auth state changes
  Stream<fb.User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  /// Check if user is authenticated
  bool get isAuthenticated {
    return _auth.currentUser != null;
  }

  /// Get current user ID
  String? get currentUserId {
    return _auth.currentUser?.uid;
  }

  /// Register new user with email and password
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final fbUser = userCredential.user;
      if (fbUser == null) {
        throw Exception('Failed to create user');
      }

      // Update display name
      await fbUser.updateDisplayName(name);

      // Create user document in Firestore
      final user = User(
        id: fbUser.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(fbUser.uid).set({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'createdAt': Timestamp.fromDate(user.createdAt),
        'updatedAt': Timestamp.fromDate(user.updatedAt),
      });

      return user;
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Password terlalu lemah');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Email sudah terdaftar');
      } else {
        throw Exception('Gagal registrasi: ${e.message}');
      }
    }
  }

  /// Login user with email and password
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final fbUser = userCredential.user;
      if (fbUser == null) {
        throw Exception('Login gagal');
      }

      // Get user data from Firestore
      return getCurrentUser();
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('Email tidak terdaftar');
      } else if (e.code == 'wrong-password') {
        throw Exception('Password salah');
      } else {
        throw Exception('Login gagal: ${e.message}');
      }
    }
  }

  /// Get current user profile from Firestore
  Future<User> getCurrentUser() async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser == null) {
        throw Exception('Tidak ada user yang login');
      }

      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      
      if (!doc.exists) {
        // Create user doc if it doesn't exist
        final user = User(
          id: fbUser.uid,
          name: fbUser.displayName ?? 'User',
          email: fbUser.email ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(fbUser.uid).set({
          'id': user.id,
          'name': user.name,
          'email': user.email,
          'createdAt': Timestamp.fromDate(user.createdAt),
          'updatedAt': Timestamp.fromDate(user.updatedAt),
        });

        return user;
      }

      return User.fromJson(doc.data() ?? {});
    } catch (e) {
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    required String name,
    String? photoURL,
  }) async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser == null) {
        throw Exception('Tidak ada user yang login');
      }

      await fbUser.updateDisplayName(name);
      if (photoURL != null) {
        await fbUser.updatePhotoURL(photoURL);
      }

      // Update Firestore
      await _firestore.collection('users').doc(fbUser.uid).update({
        'name': name,
        if (photoURL != null) 'photoURL': photoURL,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser == null || fbUser.email == null) {
        throw Exception('Tidak ada user yang login');
      }

      // Re-authenticate user
      final credential = fb.EmailAuthProvider.credential(
        email: fbUser.email!,
        password: currentPassword,
      );

      await fbUser.reauthenticateWithCredential(credential);

      // Update password
      await fbUser.updatePassword(newPassword);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        throw Exception('Password lama salah');
      } else if (e.code == 'weak-password') {
        throw Exception('Password baru terlalu lemah');
      } else {
        throw Exception('Gagal mengubah password: ${e.message}');
      }
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser == null) {
        throw Exception('Tidak ada user yang login');
      }

      // Delete user document from Firestore
      await _firestore.collection('users').doc(fbUser.uid).delete();

      // Delete user from Firebase Auth
      await fbUser.delete();
    } catch (e) {
      rethrow;
    }
  }
}
