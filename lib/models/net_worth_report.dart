import 'enums/purchasing_power_unit.dart';
import '../extensions/purchasing_power_unit_extension.dart';

/// `GET /api/net-worth/report` yanıtı — alım gücü kartının tüm verisi.
///
/// Birim dönüşümü backend'de yapılır; mobilde kur aritmetiği YOKTUR.
/// Yüzdeler backend'de 2 haneye yuvarlanmış gelir, tekrar hesaplanmaz.
class NetWorthReport {
  final String currentMonth; // "2026-08"
  final bool isBackfilled;
  final Map<PurchasingPowerUnit, NetWorthUnitStat> units;
  final double cashTry;
  final double assetsTry;

  /// Kronolojik artan sıradadır; son eleman içinde bulunulan aydır (canlı).
  final List<NetWorthSeriesPoint> series;

  /// AI erişilemediyse `null` — kart AI notu alanını çizmez, hata göstermez.
  final NetWorthInsight? insight;

  NetWorthReport({
    required this.currentMonth,
    required this.isBackfilled,
    required this.units,
    required this.cashTry,
    required this.assetsTry,
    required this.series,
    required this.insight,
  });

  NetWorthUnitStat statFor(PurchasingPowerUnit unit) =>
      units[unit] ?? NetWorthUnitStat.empty;

  factory NetWorthReport.fromMap(Map<String, dynamic> m) {
    final rawUnits = (m['units'] as Map?) ?? {};
    final breakdown = (m['breakdown'] as Map?) ?? {};
    final rawInsight = m['insight'];
    return NetWorthReport(
      currentMonth: m['currentMonth']?.toString() ?? '',
      isBackfilled: m['isBackfilled'] == true,
      units: {
        for (final u in PurchasingPowerUnit.values)
          if (rawUnits[u.apiKey] is Map)
            u: NetWorthUnitStat.fromMap(
                (rawUnits[u.apiKey] as Map).cast<String, dynamic>()),
      },
      cashTry: (breakdown['cashTry'] as num?)?.toDouble() ?? 0.0,
      assetsTry: (breakdown['assetsTry'] as num?)?.toDouble() ?? 0.0,
      series: [
        for (final p in (m['series'] as List?) ?? [])
          if (p is Map) NetWorthSeriesPoint.fromMap(p.cast<String, dynamic>()),
      ],
      insight: rawInsight is Map
          ? NetWorthInsight.fromMap(rawInsight.cast<String, dynamic>())
          : null,
    );
  }
}

/// Tek birimin (₺/$/gr) güncel değeri ve değişimi.
class NetWorthUnitStat {
  final double value;

  /// 2'den az snapshot varsa `null` — kartta delta yerine
  /// "Karşılaştırma için 1 ay daha gerek" gösterilir.
  final double? changePct;
  final double? changeAbs;
  final String symbol;

  NetWorthUnitStat({
    required this.value,
    required this.changePct,
    required this.changeAbs,
    required this.symbol,
  });

  static final NetWorthUnitStat empty =
      NetWorthUnitStat(value: 0, changePct: null, changeAbs: null, symbol: '');

  factory NetWorthUnitStat.fromMap(Map<String, dynamic> m) {
    return NetWorthUnitStat(
      value: (m['value'] as num?)?.toDouble() ?? 0.0,
      changePct: (m['changePct'] as num?)?.toDouble(),
      changeAbs: (m['changeAbs'] as num?)?.toDouble(),
      symbol: m['symbol']?.toString() ?? '',
    );
  }
}

/// Sparkline/grafik için tek aylık nokta.
class NetWorthSeriesPoint {
  final String monthKey; // "2026-02"
  final double tryValue;
  final double usdValue;
  final double goldValue;
  final Map<String, double> rates;

  NetWorthSeriesPoint({
    required this.monthKey,
    required this.tryValue,
    required this.usdValue,
    required this.goldValue,
    required this.rates,
  });

  double valueFor(PurchasingPowerUnit unit) {
    switch (unit) {
      case PurchasingPowerUnit.tl:
        return tryValue;
      case PurchasingPowerUnit.usd:
        return usdValue;
      case PurchasingPowerUnit.gold:
        return goldValue;
    }
  }

  factory NetWorthSeriesPoint.fromMap(Map<String, dynamic> m) {
    return NetWorthSeriesPoint(
      monthKey: m['monthKey']?.toString() ?? '',
      tryValue: (m['try'] as num?)?.toDouble() ?? 0.0,
      usdValue: (m['usd'] as num?)?.toDouble() ?? 0.0,
      goldValue: (m['gold'] as num?)?.toDouble() ?? 0.0,
      rates: {
        for (final e in ((m['rates'] as Map?) ?? {}).entries)
          e.key.toString(): (e.value as num?)?.toDouble() ?? 0.0,
      },
    );
  }
}

/// AI yorumu — segment başına metin varyantı taşır.
class NetWorthInsight {
  final String text; // TL için varsayılan
  final Map<String, String> texts; // apiKey -> metin
  final DateTime? generatedAt;
  final bool fromCache;

  NetWorthInsight({
    required this.text,
    required this.texts,
    required this.generatedAt,
    required this.fromCache,
  });

  String textFor(PurchasingPowerUnit unit) {
    final t = texts[unit.apiKey];
    return (t == null || t.isEmpty) ? text : t;
  }

  factory NetWorthInsight.fromMap(Map<String, dynamic> m) {
    return NetWorthInsight(
      text: m['text']?.toString() ?? '',
      texts: {
        for (final e in ((m['texts'] as Map?) ?? {}).entries)
          e.key.toString(): e.value?.toString() ?? '',
      },
      generatedAt:
          DateTime.tryParse(m['generatedAt']?.toString() ?? '')?.toLocal(),
      fromCache: m['fromCache'] == true,
    );
  }
}
