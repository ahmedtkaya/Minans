import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../main_page.dart';
import 'login_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Bağlantı bekleniyor
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F6FA),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFACCFA3),
                strokeWidth: 2,
              ),
            ),
          );
        }

        // Kullanıcı giriş yaptıysa → MainPage
        if (snapshot.hasData && snapshot.data != null) {
          return const MainPage();
        }

        // Giriş yapılmadıysa → LoginPage
        return const LoginPage();
      },
    );
  }
}
