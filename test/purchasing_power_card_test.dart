import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_financial_v1/models/net_worth_report.dart';
import 'package:my_financial_v1/services/api_exception.dart';
import 'package:my_financial_v1/services/net_worth_service.dart';
import 'package:my_financial_v1/theme/app_theme.dart';
import 'package:my_financial_v1/widgets/report_page/opening_balance_prompt.dart';
import 'package:my_financial_v1/widgets/report_page/purchasing_power_card.dart';

/// fetchReport davranışı dışarıdan verilen sahte servis.
class _FakeNetWorthService extends NetWorthService {
  final Future<NetWorthReportResult> Function() onFetch;
  _FakeNetWorthService(this.onFetch);

  @override
  Future<NetWorthReportResult> fetchReport({
    int months = 6,
    int compareMonths = 3,
    bool forceRefresh = false,
  }) =>
      onFetch();
}

NetWorthReport _report({double? changePct}) => NetWorthReport.fromMap({
      'currentMonth': '2026-08',
      'isBackfilled': true,
      'units': {
        'try': {
          'value': 142500.0,
          'changePct': changePct,
          'changeAbs': changePct == null ? null : 10500.0,
          'symbol': '₺',
        },
      },
      'breakdown': {'cashTry': 96400.0, 'assetsTry': 46100.0},
      'series': [
        for (var i = 0; i < 6; i++)
          {'monthKey': '2026-0${i + 2}', 'try': 100000.0 + i * 8000, 'usd': 3000.0, 'gold': 30.0},
      ],
      'insight': null,
    });

Future<void> _pump(WidgetTester tester, NetWorthService service) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: PurchasingPowerCard(service: service)),
    ),
  );
  await tester.pump(); // fetchReport future'ının çözülmesi
  await tester.pump();
}

void main() {
  testWidgets('OPENING_BALANCE_REQUIRED → kurulum kartı çizilir',
      (tester) async {
    final service = _FakeNetWorthService(
      () => throw ApiException(400, 'OPENING_BALANCE_REQUIRED', 'gerekli'),
    );
    await _pump(tester, service);
    expect(find.byType(OpeningBalancePrompt), findsOneWidget);
    expect(find.text('Kaydet ve Başla'), findsOneWidget);
  });

  testWidgets('veri varsa değer + delta gösterilir', (tester) async {
    final service = _FakeNetWorthService(
      () async => NetWorthReportResult(
        _report(changePct: 8.0),
        DateTime.now(),
        stale: false,
      ),
    );
    await _pump(tester, service);
    expect(find.text('142.500 ₺'), findsOneWidget);
    expect(find.textContaining('%8'), findsOneWidget);
    expect(find.text('3 ayda'), findsOneWidget);
  });

  testWidgets('changePct null → "1 ay daha gerek" notu', (tester) async {
    final service = _FakeNetWorthService(
      () async => NetWorthReportResult(
        _report(changePct: null),
        DateTime.now(),
        stale: false,
      ),
    );
    await _pump(tester, service);
    expect(find.text('142.500 ₺'), findsOneWidget);
    expect(find.text('Karşılaştırma için 1 ay daha gerek'), findsOneWidget);
  });

  testWidgets('ağ hatası ve cache yokken kart sessizce gizlenir',
      (tester) async {
    final service = _FakeNetWorthService(
      () => throw NetWorthException('Alım gücü verisi alınamadı: ağ yok'),
    );
    await _pump(tester, service);
    expect(find.text('ALIM GÜCÜ'), findsNothing);
    expect(find.byType(OpeningBalancePrompt), findsNothing);
    expect(find.textContaining('alınamadı'), findsNothing); // hata kutusu yok
  });
}
