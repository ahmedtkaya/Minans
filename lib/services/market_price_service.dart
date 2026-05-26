import 'dart:convert';
import 'package:http/http.dart' as http;

class MarketPrices {
  final double usdTry; // 1 USD → TRY
  final double eurTry; // 1 EUR → TRY
  final double goldTry; // 1 gram altın → TRY

  const MarketPrices({
    required this.usdTry,
    required this.eurTry,
    required this.goldTry,
  });
}

class MarketPriceService {
  // API key yok, rate limit yok, tamamen ücretsiz
  // CDN (primary) + Cloudflare Pages (fallback)
  static const _primary =
      'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.min.json';
  static const _fallback =
      'https://latest.currency-api.pages.dev/v1/currencies/usd.min.json';

  static const _troyOunceToGram = 31.1035;

  Future<MarketPrices> fetchPrices() async {
    final data = await _fetchWithFallback();

    // data['usd'] → { "try": 38.5, "eur": 0.92, "xau": 0.00031, ... }
    final rates = data['usd'] as Map<String, dynamic>;

    final usdTry = _parse(rates['try']);
    final eurUsd = _parse(rates['eur']); // 1 USD = X EUR → 1 EUR = 1/X USD
    final xauUsd = _parse(
      rates['xau'],
    ); // 1 USD = X XAU (ons) → 1 XAU = 1/X USD

    // 1 EUR → TRY
    final eurTry = eurUsd > 0 ? usdTry / eurUsd : 0.0;

    // 1 gram altın → TRY
    // xauUsd = kaç ons = 1 USD  →  1 ons = 1/xauUsd USD  →  1 gram = (1/xauUsd)/31.1035 USD
    final goldTry = xauUsd > 0 ? (usdTry / xauUsd) / _troyOunceToGram : 0.0;

    return MarketPrices(usdTry: usdTry, eurTry: eurTry, goldTry: goldTry);
  }

  Future<Map<String, dynamic>> _fetchWithFallback() async {
    try {
      return await _fetch(_primary);
    } catch (_) {
      return await _fetch(_fallback);
    }
  }

  Future<Map<String, dynamic>> _fetch(String url) async {
    final res = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return json.decode(res.body) as Map<String, dynamic>;
  }

  double _parse(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0.0;
}
