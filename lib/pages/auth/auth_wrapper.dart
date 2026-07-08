import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../main_page.dart';
import 'login_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  /// Saklı token varsa kullanıcıyı sunucudan doğrular ve önbelleğe alır.
  Future<bool> _resolveSession() async {
    final auth = AuthService();
    if (!await auth.isLoggedIn) return false;
    final user = await auth.getCurrentUserModel();
    return user != null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _resolveSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return (snapshot.data ?? false) ? const MainPage() : const LoginPage();
      },
    );
  }
}
