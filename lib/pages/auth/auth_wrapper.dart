import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main_page.dart';
import 'login_page.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  // Stream bir kez oluşturulur, rebuild'lerde sıfırlanmaz
  final Stream<User?> _authStream = FirebaseAuth.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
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

        if (snapshot.hasData && snapshot.data != null) {
          return const MainPage();
        }

        return const LoginPage();
      },
    );
  }
}
