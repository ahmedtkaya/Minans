/// Backend REST API yapılandırması.
///
/// Base URL derleme sırasında `--dart-define` ile geçersiz kılınabilir:
///   flutter run --dart-define=API_BASE_URL=http://89.47.113.79:8000
///
/// Ortam varsayılanları:
/// - Android emülatör : http://10.0.2.2:8000
/// - iOS simülatör    : http://localhost:8000
/// - Uzak sunucu      : http://89.47.113.79:8000
/// - URL              : https://minans.com.tr
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '//https://minans.com.tr',
  );

  static const Duration timeout = Duration(seconds: 30);
}
