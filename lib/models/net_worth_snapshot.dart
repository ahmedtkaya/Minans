import 'enums/purchasing_power_unit.dart';

/// `GET /api/net-worth/snapshots` yanıtındaki tek aylık kayıt.
class NetWorthSnapshot {
  final String id;
  final String monthKey; // "2026-07"
  final DateTime capturedAt;
  final bool isFinal;

  /// `live` (içinde bulunulan ay), `backfill`, `estimated`
  /// (o ayın kur verisi yoktu, en yakın kur kullanıldı).
  final String source;

  final double cashTry;
  final double assetsTry;
  final double netWorthTry;
  final double netWorthUsd;
  final double netWorthGold;
  final Map<String, double> rates;

  NetWorthSnapshot({
    required this.id,
    required this.monthKey,
    required this.capturedAt,
    required this.isFinal,
    required this.source,
    required this.cashTry,
    required this.assetsTry,
    required this.netWorthTry,
    required this.netWorthUsd,
    required this.netWorthGold,
    required this.rates,
  });

  bool get isEstimated => source == 'estimated';

  double valueFor(PurchasingPowerUnit unit) {
    switch (unit) {
      case PurchasingPowerUnit.tl:
        return netWorthTry;
      case PurchasingPowerUnit.usd:
        return netWorthUsd;
      case PurchasingPowerUnit.gold:
        return netWorthGold;
    }
  }

  factory NetWorthSnapshot.fromMap(Map<String, dynamic> m) {
    return NetWorthSnapshot(
      id: m['id']?.toString() ?? '',
      monthKey: m['monthKey']?.toString() ?? '',
      capturedAt:
          DateTime.tryParse(m['capturedAt']?.toString() ?? '')?.toLocal() ??
              DateTime.fromMillisecondsSinceEpoch(0),
      isFinal: m['isFinal'] == true,
      source: m['source']?.toString() ?? '',
      cashTry: (m['cashTry'] as num?)?.toDouble() ?? 0.0,
      assetsTry: (m['assetsTry'] as num?)?.toDouble() ?? 0.0,
      netWorthTry: (m['netWorthTry'] as num?)?.toDouble() ?? 0.0,
      netWorthUsd: (m['netWorthUsd'] as num?)?.toDouble() ?? 0.0,
      netWorthGold: (m['netWorthGold'] as num?)?.toDouble() ?? 0.0,
      rates: {
        for (final e in ((m['rates'] as Map?) ?? {}).entries)
          e.key.toString(): (e.value as num?)?.toDouble() ?? 0.0,
      },
    );
  }
}
