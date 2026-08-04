import 'package:flutter_test/flutter_test.dart';
import 'package:my_financial_v1/extensions/purchasing_power_unit_extension.dart';
import 'package:my_financial_v1/models/enums/purchasing_power_unit.dart';
import 'package:my_financial_v1/models/net_worth_report.dart';
import 'package:my_financial_v1/models/net_worth_snapshot.dart';

void main() {
  group('NetWorthReport.fromMap', () {
    test('tam yanıtı doğru ayrıştırır', () {
      final report = NetWorthReport.fromMap({
        'currentMonth': '2026-08',
        'isBackfilled': true,
        'units': {
          'try': {
            'value': 142500.00,
            'changePct': 8.0,
            'changeAbs': 10500.00,
            'symbol': '₺',
          },
          'usd': {
            'value': 2940.29,
            'changePct': -7.55,
            'changeAbs': -240.11,
            'symbol': '\$',
          },
          'gold': {
            'value': 29.81,
            'changePct': -12.61,
            'changeAbs': -4.30,
            'symbol': 'gr',
          },
        },
        'breakdown': {'cashTry': 96400.00, 'assetsTry': 46100.00},
        'series': [
          {
            'monthKey': '2026-02',
            'try': 118000.00,
            'usd': 3050.12,
            'gold': 33.90,
            'rates': {'usdTry': 38.688, 'eurTry': 41.902, 'goldGramTry': 3480.83},
          },
        ],
        'insight': {
          'text': 'TL bakiyen büyüdü…',
          'texts': {'try': 'a', 'usd': 'b', 'gold': 'c'},
          'generatedAt': '2026-08-01T06:12:44Z',
          'fromCache': true,
        },
      });

      expect(report.currentMonth, '2026-08');
      expect(report.isBackfilled, true);
      expect(report.statFor(PurchasingPowerUnit.tl).value, 142500.00);
      expect(report.statFor(PurchasingPowerUnit.usd).changePct, -7.55);
      expect(report.statFor(PurchasingPowerUnit.gold).symbol, 'gr');
      expect(report.cashTry, 96400.00);
      expect(report.assetsTry, 46100.00);
      expect(report.series, hasLength(1));
      expect(report.series.first.valueFor(PurchasingPowerUnit.gold), 33.90);
      expect(report.series.first.rates['usdTry'], 38.688);
      expect(report.insight!.fromCache, true);
      expect(report.insight!.textFor(PurchasingPowerUnit.usd), 'b');
    });

    test('insight null olabilir — kart yine tam çalışır', () {
      final report = NetWorthReport.fromMap({
        'currentMonth': '2026-08',
        'isBackfilled': true,
        'units': {},
        'breakdown': {},
        'series': [],
        'insight': null,
      });
      expect(report.insight, isNull);
      // Eksik birim boş stat'a düşer, patlamaz.
      expect(report.statFor(PurchasingPowerUnit.tl).value, 0);
    });

    test('changePct/changeAbs null olabilir (2\'den az snapshot)', () {
      final report = NetWorthReport.fromMap({
        'currentMonth': '2026-08',
        'isBackfilled': true,
        'units': {
          'try': {'value': 1000.0, 'changePct': null, 'changeAbs': null, 'symbol': '₺'},
        },
        'series': [
          {'monthKey': '2026-08', 'try': 1000.0, 'usd': 30.0, 'gold': 0.3},
        ],
      });
      final stat = report.statFor(PurchasingPowerUnit.tl);
      expect(stat.changePct, isNull);
      expect(stat.changeAbs, isNull);
      expect(report.series, hasLength(1));
    });

    test('insight.texts eksik segmentte varsayılan metne düşer', () {
      final insight = NetWorthInsight.fromMap({
        'text': 'varsayılan',
        'texts': {'usd': 'dolar metni'},
      });
      expect(insight.textFor(PurchasingPowerUnit.tl), 'varsayılan');
      expect(insight.textFor(PurchasingPowerUnit.usd), 'dolar metni');
      expect(insight.textFor(PurchasingPowerUnit.gold), 'varsayılan');
    });
  });

  group('NetWorthSnapshot.fromMap', () {
    test('kaynak ve değerleri ayrıştırır', () {
      final s = NetWorthSnapshot.fromMap({
        'id': 'x',
        'monthKey': '2026-07',
        'capturedAt': '2026-07-31T20:59:59Z',
        'isFinal': true,
        'source': 'estimated',
        'cashTry': 96400.00,
        'assetsTry': 46100.00,
        'netWorthTry': 142500.00,
        'netWorthUsd': 2940.29,
        'netWorthGold': 29.81,
        'rates': {'usdTry': 38.688},
      });
      expect(s.isEstimated, true);
      expect(s.valueFor(PurchasingPowerUnit.usd), 2940.29);
      expect(s.valueFor(PurchasingPowerUnit.tl), 142500.00);
    });
  });

  group('PurchasingPowerUnit.format', () {
    test('TL 0 hane, binlik ayraçlı', () {
      expect(PurchasingPowerUnit.tl.format(142500.00), '142.500 ₺');
    });

    test('USD 0 hane', () {
      expect(PurchasingPowerUnit.usd.format(2940.29), '2.940 \$');
    });

    test('gram 1 hane ve ≈ öneki', () {
      expect(PurchasingPowerUnit.gold.format(29.81), '≈29,8 gr');
    });

    test('işaretli delta ≈ almaz', () {
      expect(PurchasingPowerUnit.gold.format(-4.30, sign: true), '−4,3 gr');
      expect(PurchasingPowerUnit.tl.format(10500.00, sign: true), '+10.500 ₺');
    });
  });
}
