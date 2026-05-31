import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main_page.dart';
import 'login_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Uygulama açılışında mevcut oturum kontrolü
    final user = FirebaseAuth.instance.currentUser;
    return user != null ? const MainPage() : const LoginPage();
  }
}
