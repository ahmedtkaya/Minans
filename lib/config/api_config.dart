import 'package:flutter/foundation.dart';

/// Backend REST API yapılandırması.
///
/// Base URL otomatik seçilir, elle değiştirmeye gerek yoktur:
/// - Release build        : https://minans.com.tr
/// - Debug/Profile        : platforma göre yerel backend
///   - Android emülatör   : http://10.0.2.2:8000
///   - iOS simülatör      : http://localhost:8000
///
/// Gerekirse `--dart-define` ile geçersiz kılınabilir (örn. fiziksel
/// cihazda debug için makinenin LAN IP'si, ya da debug'da prod'a bağlanmak):
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
///   flutter run --dart-define=API_BASE_URL=https://minans.com.tr
class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kReleaseMode) return 'https://minans.com.tr';
    // Debug/profile: Android emülatörü host makineye 10.0.2.2 üzerinden
    // ulaşır, iOS simülatörü doğrudan localhost kullanır.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static const Duration timeout = Duration(seconds: 30);
}
