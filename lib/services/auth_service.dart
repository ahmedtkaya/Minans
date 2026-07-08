import '../models/user_model.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'notification_service.dart';
import 'token_storage.dart';

/// JWT tabanlı kimlik doğrulama servisi (Firebase Auth yerine REST).
///
/// Hata mesajları backend'den doğrudan Türkçe döner ([ApiException.message]),
/// bu yüzden UI `e.toString()` ile mesajı gösterebilir.
class AuthService {
  final _api = ApiClient();
  final _tokens = TokenStorage();

  /// Oturumdaki kullanıcının bellek içi önbelleği.
  /// UI (dashboard selamlaması, profil) senkron erişim için kullanır.
  static UserModel? currentUser;

  // ─────────────────────────────────────────────────────
  // Register
  // ─────────────────────────────────────────────────────

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/api/auth/register', auth: false, body: {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim(),
      'password': password.trim(),
    });
    await _tokens.save(data['accessToken'], data['refreshToken']);
    final user = UserModel.fromJson(data['user']);
    currentUser = user;
    await NotificationService.login(user.uid);
    return user;
  }

  // ─────────────────────────────────────────────────────
  // Login
  // ─────────────────────────────────────────────────────

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/api/auth/login', auth: false, body: {
      'email': email.trim(),
      'password': password.trim(),
    });
    await _tokens.save(data['accessToken'], data['refreshToken']);
    final user = UserModel.fromJson(data['user']);
    currentUser = user;
    await NotificationService.login(user.uid);
    return user;
  }

  // ─────────────────────────────────────────────────────
  // Logout
  // ─────────────────────────────────────────────────────

  Future<void> signOut() async {
    final rt = await _tokens.refreshToken;
    if (rt != null) {
      try {
        await _api
            .post('/api/auth/logout', auth: false, body: {'refreshToken': rt});
      } catch (_) {
        // Sunucuya ulaşılamasa da yerel oturumu kapatmaya devam et.
      }
    }
    await NotificationService.logout();
    await _tokens.clear();
    currentUser = null;
  }

  // ─────────────────────────────────────────────────────
  // Current User
  // ─────────────────────────────────────────────────────

  Future<bool> get isLoggedIn async => (await _tokens.accessToken) != null;

  /// GET /api/auth/me — kullanıcıyı sunucudan çekip önbelleği tazeler.
  Future<UserModel?> getCurrentUserModel() async {
    if (currentUser != null) return currentUser;
    try {
      final data = await _api.get('/api/auth/me');
      final user = UserModel.fromJson(data);
      currentUser = user;
      return user;
    } on ApiException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
