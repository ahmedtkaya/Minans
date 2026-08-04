import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/net_worth_report.dart';
import '../models/net_worth_snapshot.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Alım gücü verisi alınamadığında fırlatılır; [message] doğrudan
/// kullanıcıya gösterilebilir Türkçe metindir.
class NetWorthException implements Exception {
  final String message;
  NetWorthException(this.message);

  @override
  String toString() => message;
}

/// [NetWorthService.fetchReport] sonucu.
///
/// [stale] true ise ağ hatası nedeniyle eski cache gösteriliyor demektir —
/// kartın üstünde "1 Ağu 09:14 itibarıyla" notu çıkar.
class NetWorthReportResult {
  final NetWorthReport report;
  final DateTime fetchedAt;
  final bool stale;

  NetWorthReportResult(this.report, this.fetchedAt, {required this.stale});
}

/// `POST /api/net-worth/backfill` sonucu.
class BackfillResult {
  /// 202 döndü — işlem sürüyor, 2 sn arayla `fetchReport(forceRefresh: true)`
  /// ile yoklanmalı.
  final bool processing;
  final bool alreadyBackfilled;

  BackfillResult({required this.processing, required this.alreadyBackfilled});
}

/// Backend'in `/api/net-worth` uçlarını saran servis.
///
/// Birim dönüşümü (₺/$/gr) tamamen backend'de yapılır — burada ve
/// widget'larda kur aritmetiği YAZILMAZ.
///
/// Offline cache: son başarılı rapor `shared_preferences`'ta
/// [_cacheKey] altında tutulur. Aynı gün içinde tekrar istek atılmaz
/// (`forceRefresh` hariç); ay/gün değişince cache bayatlar, ağ hatasında
/// eski cache `stale: true` ile döner.
class NetWorthService {
  static const _cacheKey = 'net_worth_report_cache';
  static const _timeout = Duration(seconds: 8);

  final ApiClient _api;
  NetWorthService([ApiClient? api]) : _api = api ?? ApiClient();

  Future<NetWorthReportResult> fetchReport({
    int months = 6,
    int compareMonths = 3,
    bool forceRefresh = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (!forceRefresh) {
      final cached = _readCache(prefs);
      if (cached != null && _isSameDay(cached.fetchedAt, DateTime.now())) {
        return cached;
      }
    }

    try {
      final data = await _api.get('/api/net-worth/report', query: {
        'months': months,
        'compareMonths': compareMonths,
      }).timeout(_timeout);
      final map = (data as Map).cast<String, dynamic>();
      final now = DateTime.now();
      await prefs.setString(
        _cacheKey,
        jsonEncode({'cachedAt': now.toIso8601String(), 'report': map}),
      );
      return NetWorthReportResult(NetWorthReport.fromMap(map), now,
          stale: false);
    } on ApiException catch (e) {
      // Kurulum durumu — kart OpeningBalancePrompt'a geçer; cache anlamsız.
      if (e.code == 'OPENING_BALANCE_REQUIRED') {
        await prefs.remove(_cacheKey);
        rethrow;
      }
      // MARKET_DATA_UNAVAILABLE dahil diğer hatalar: cache varsa cache göster.
      return _cacheOrThrow(prefs, e.message);
    } on NetWorthException {
      rethrow;
    } catch (e) {
      return _cacheOrThrow(prefs, '$e');
    }
  }

  Future<List<NetWorthSnapshot>> fetchSnapshots({int limit = 24}) async {
    try {
      final data = await _api
          .get('/api/net-worth/snapshots', query: {'limit': limit})
          .timeout(_timeout);
      return [
        for (final s in (data as List? ?? []))
          if (s is Map) NetWorthSnapshot.fromMap(s.cast<String, dynamic>()),
      ];
    } on ApiException catch (e) {
      throw NetWorthException('Alım gücü verisi alınamadı: ${e.message}');
    } catch (e) {
      throw NetWorthException('Alım gücü verisi alınamadı: $e');
    }
  }

  /// Açılış bakiyesini kaydeder. Sunucu tüm snapshot'ları siler ve backfill
  /// damgasını sıfırlar; bu yüzden yerel cache de temizlenir — ardından
  /// [triggerBackfill] çağrılmalıdır.
  Future<void> setOpeningBalance(double amount, DateTime date) async {
    try {
      await _api.patch('/api/auth/me/opening-balance', body: {
        'openingBalance': amount,
        'openingBalanceDate':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      }).timeout(_timeout);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
    } on ApiException catch (e) {
      throw NetWorthException('Açılış bakiyesi kaydedilemedi: ${e.message}');
    } catch (e) {
      throw NetWorthException('Açılış bakiyesi kaydedilemedi: $e');
    }
  }

  /// Tek seferlik geçmiş doldurma (idempotent, en fazla 36 ay).
  Future<BackfillResult> triggerBackfill() async {
    try {
      // Backfill 3 sn'yi aşarsa sunucu 202 döner; istek yine de uzun
      // sürebileceğinden rapor timeout'undan daha geniş bekleriz.
      final data = await _api
          .post('/api/net-worth/backfill')
          .timeout(const Duration(seconds: 15));
      final map = data is Map ? data.cast<String, dynamic>() : const {};
      return BackfillResult(
        processing: map['status'] == 'processing',
        alreadyBackfilled: map['alreadyBackfilled'] == true,
      );
    } on ApiException catch (e) {
      throw NetWorthException('Geçmiş hazırlanamadı: ${e.message}');
    } catch (e) {
      throw NetWorthException('Geçmiş hazırlanamadı: $e');
    }
  }

  // ── Cache yardımcıları ────────────────────────────────────────────────────

  NetWorthReportResult? _readCache(SharedPreferences prefs) {
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final decoded = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final cachedAt = DateTime.tryParse(decoded['cachedAt']?.toString() ?? '');
      final report = decoded['report'];
      if (cachedAt == null || report is! Map) return null;
      return NetWorthReportResult(
        NetWorthReport.fromMap(report.cast<String, dynamic>()),
        cachedAt,
        stale: false,
      );
    } catch (_) {
      return null; // bozuk cache sessizce yok sayılır
    }
  }

  NetWorthReportResult _cacheOrThrow(SharedPreferences prefs, String error) {
    final cached = _readCache(prefs);
    if (cached != null) {
      return NetWorthReportResult(cached.report, cached.fetchedAt, stale: true);
    }
    throw NetWorthException('Alım gücü verisi alınamadı: $error');
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
