import 'api_client.dart';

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

/// Piyasa fiyatları (USD/EUR/gram-altın → TRY).
/// Fiyat kaynağı ve ~15 dk önbellek artık backend tarafında.
class MarketPriceService {
  final _api = ApiClient();

  Future<MarketPrices> fetchPrices() async {
    final d = await _api.get('/api/market/prices');
    return MarketPrices(
      usdTry: _parse(d['usdTry']),
      eurTry: _parse(d['eurTry']),
      goldTry: _parse(d['goldTry']),
    );
  }

  double _parse(dynamic v) => (v as num?)?.toDouble() ?? 0.0;
}
