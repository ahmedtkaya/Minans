import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Tüm REST çağrılarının geçtiği HTTP sarmalayıcı.
///
/// - Korumalı isteklere otomatik `Authorization: Bearer <accessToken>` ekler.
/// - `401` alınca bir kez `/api/auth/refresh` ile token yeniler ve isteği
///   tekrar dener (refresh rotasyonlu: yeni token'lar saklanır).
class ApiClient {
  final _tokens = TokenStorage();
  final _http = http.Client();

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = query?.map((k, v) => MapEntry(k, v?.toString()))
      ?..removeWhere((_, v) => v == null);
    return Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: (q?.isEmpty ?? true) ? null : q);
  }

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      final t = await _tokens.accessToken;
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  /// Ana istek metodu. 401 token-expired olursa bir kez refresh + retry dener.
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool auth = true,
    bool retried = false,
  }) async {
    final res = await _send(method, path, query: query, body: body, auth: auth);

    if (res.statusCode == 401 && auth && !retried) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        return request(method, path,
            query: query, body: body, auth: auth, retried: true);
      }
    }

    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    throw ApiException.fromResponse(
      res.statusCode,
      decoded is Map<String, dynamic> ? decoded : {},
    );
  }

  Future<http.Response> _send(String method, String path,
      {Map<String, dynamic>? query, Object? body, bool auth = true}) async {
    final uri = _uri(path, query);
    final headers = await _headers(auth: auth);
    final payload = body == null ? null : jsonEncode(body);
    switch (method) {
      case 'GET':
        return _http.get(uri, headers: headers).timeout(ApiConfig.timeout);
      case 'POST':
        return _http
            .post(uri, headers: headers, body: payload)
            .timeout(ApiConfig.timeout);
      case 'PATCH':
        return _http
            .patch(uri, headers: headers, body: payload)
            .timeout(ApiConfig.timeout);
      case 'DELETE':
        return _http
            .delete(uri, headers: headers, body: payload)
            .timeout(ApiConfig.timeout);
      default:
        throw ArgumentError('Desteklenmeyen method: $method');
    }
  }

  Future<bool> _tryRefresh() async {
    final rt = await _tokens.refreshToken;
    if (rt == null) return false;
    final res = await _send('POST', '/api/auth/refresh',
        body: {'refreshToken': rt}, auth: false);
    if (res.statusCode != 200) {
      await _tokens.clear();
      return false;
    }
    final data = jsonDecode(res.body);
    await _tokens.save(data['accessToken'], data['refreshToken']);
    return true;
  }

  // ── Kısayollar ────────────────────────────────────────────────────────────
  Future<dynamic> get(String p, {Map<String, dynamic>? query}) =>
      request('GET', p, query: query);
  Future<dynamic> post(String p, {Object? body, bool auth = true}) =>
      request('POST', p, body: body, auth: auth);
  Future<dynamic> patch(String p, {Object? body}) =>
      request('PATCH', p, body: body);
  Future<dynamic> delete(String p, {Object? body}) =>
      request('DELETE', p, body: body);
}
