import 'api_client.dart';

/// OneSignal push aboneliğini backend'e bağlar/çözer.
///
/// Cihaz tarafı push kaydı OneSignal SDK'sı ile yapılır; bu servis yalnızca
/// oturum açan kullanıcının OneSignal player id'sini backend'e bildirir.
class PushService {
  final _api = ApiClient();

  Future<void> subscribe(String playerId) async =>
      _api.post('/api/push/subscribe', body: {'onesignalPlayerId': playerId});

  Future<void> unsubscribe(String playerId) async =>
      _api.post('/api/push/unsubscribe', body: {'onesignalPlayerId': playerId});
}
