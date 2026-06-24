import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─────────────────────────────────────────────────────
  // Current User
  // ─────────────────────────────────────────────────────

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────────────
  // Register
  // ─────────────────────────────────────────────────────

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = UserModel(
        uid: credential.user!.uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
      );

      await _db.collection('users').doc(credential.user!.uid).set(user.toMap());

      await credential.user!.updateDisplayName(user.fullName);

      await NotificationService.login(credential.user!.uid);

      return user;
    } on FirebaseAuthException catch (e) {
      throw _authError(e.code);
    }
  }

  // ─────────────────────────────────────────────────────
  // Login
  // ─────────────────────────────────────────────────────

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final doc = await _db.collection('users').doc(credential.user!.uid).get();

      if (!doc.exists || doc.data() == null) {
        throw 'Kullanıcı bilgisi bulunamadı.';
      }

      await NotificationService.login(credential.user!.uid);

      return UserModel.fromMap(credential.user!.uid, doc.data()!);
    } on FirebaseAuthException catch (e) {
      throw _authError(e.code);
    }
  }

  // ─────────────────────────────────────────────────────
  // Logout
  // ─────────────────────────────────────────────────────

  Future<void> signOut() async {
    try {
      await NotificationService.logout();
      await _auth.signOut();
    } catch (e) {
      throw 'Çıkış yapılırken hata oluştu.';
    }
  }

  // ─────────────────────────────────────────────────────
  // Current User Model
  // ─────────────────────────────────────────────────────

  Future<UserModel?> getCurrentUserModel() async {
    try {
      final user = currentUser;

      if (user == null) return null;

      final doc = await _db.collection('users').doc(user.uid).get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return UserModel.fromMap(user.uid, doc.data()!);
    } catch (e) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────
  // Error Messages
  // ─────────────────────────────────────────────────────

  String _authError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Bu e-posta zaten kullanımda.';

      case 'invalid-email':
        return 'Geçersiz e-posta adresi.';

      case 'weak-password':
        return 'Şifre en az 6 karakter olmalı.';

      case 'user-not-found':
        return 'Kullanıcı bulunamadı.';

      case 'wrong-password':
        return 'Şifre hatalı.';

      case 'invalid-credential':
        return 'E-posta veya şifre hatalı.';

      case 'too-many-requests':
        return 'Çok fazla deneme yapıldı. Lütfen daha sonra tekrar deneyin.';

      default:
        return 'Bir hata oluştu.';
    }
  }
}
