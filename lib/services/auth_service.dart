import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // Mevcut kullanıcı
  User? get currentUser => _auth.currentUser;

  // Auth durum stream'i — null: giriş yok, User: giriş var
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Kayıt Ol ────────────────────────────────────────────────────────────

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = UserModel(
        uid: cred.user!.uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
      );

      // Kullanıcı profilini Firestore'a kaydet
      await _db.collection('users').doc(cred.user!.uid).set(user.toMap());

      // Firebase Auth displayName güncelle
      await cred.user!.updateDisplayName(user.fullName);

      return user;
    } on FirebaseAuthException catch (e) {
      throw _authError(e.code);
    }
  }

  // ── Giriş Yap ───────────────────────────────────────────────────────────

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final doc = await _db.collection('users').doc(cred.user!.uid).get();

      return UserModel.fromMap(cred.user!.uid, doc.data()!);
    } on FirebaseAuthException catch (e) {
      throw _authError(e.code);
    }
  }

  // ── Çıkış Yap ───────────────────────────────────────────────────────────

  Future<void> signOut() => _auth.signOut();

  // ── Kullanıcı Profili ────────────────────────────────────────────────────

  Future<UserModel?> getCurrentUserModel() async {
    final user = currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    return UserModel.fromMap(user.uid, doc.data()!);
  }

  // ── Hata mesajları ───────────────────────────────────────────────────────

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
        return 'Çok fazla deneme. Lütfen bekle.';
      default:
        return 'Bir hata oluştu. Tekrar dene.';
    }
  }
}
