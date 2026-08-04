import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../extensions/purchasing_power_unit_extension.dart';
import '../models/enums/purchasing_power_unit.dart';
import '../models/net_worth_report.dart';
import '../models/net_worth_snapshot.dart';
import '../services/net_worth_service.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import '../widgets/common/app_ui.dart';
import '../widgets/report_page/purchasing_power_unit_selector.dart';

/// Alım gücü detayı — tam boy grafik + aylık snapshot tablosu.
/// Rapor karttan hazır gelir; yalnızca snapshot listesi burada çekilir.
class PurchasingPowerPage extends StatefulWidget {
  final NetWorthReport report;
  final PurchasingPowerUnit initialUnit;
  final NetWorthService? service;

  const PurchasingPowerPage({
    super.key,
    required this.report,
    this.initialUnit = PurchasingPowerUnit.tl,
    this.service,
  });

  @override
  State<PurchasingPowerPage> createState() => _PurchasingPowerPageState();
}

class _PurchasingPowerPageState extends State<PurchasingPowerPage> {
  late PurchasingPowerUnit _unit = widget.initialUnit;
  late final Future<List<NetWorthSnapshot>> _snapshots =
      (widget.service ?? NetWorthService()).fetchSnapshots();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final report = widget.report;
    final stat = report.statFor(_unit);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: c.textPrimary),
                  ),
                  Expanded(
                    child: Text(
                      'Alım Gücü Karnesi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  PurchasingPowerUnitSelector(
                    selected: _unit,
                    onChanged: (u) => setState(() => _unit = u),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _valueHeader(c, stat),
                    const SizedBox(height: 16),
                    AppCard(
                      radius: AppColors.radiusL,
                      padding: const EdgeInsets.fromLTRB(10, 18, 16, 10),
                      child: SizedBox(height: 220, child: _chart(c)),
                    ),
                    const SizedBox(height: 12),
                    _breakdown(c, report),
                    if (report.insight != null) ...[
                      const SizedBox(height: 12),
                      AppCard(
                        radius: AppColors.radiusL,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.auto_awesome, size: 15, color: c.gold),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                report.insight!.textFor(_unit),
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SectionHeader(title: 'Aylık Kayıtlar'),
                    _snapshotList(c),
                    const SizedBox(height: 10),
                    Text(
                      '≈ Gram altın değeri saf pariteden hesaplanır; piyasa/külçe '
                      'makası nedeniyle yaklaşıktır.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: c.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _valueHeader(AppColors c, NetWorthUnitStat stat) {
    final pct = stat.changePct;
    final color =
        pct == null ? c.textTertiary : (pct >= 0 ? c.gainColor : c.lossColor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _unit.format(stat.value),
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: c.textPrimary,
            fontFamily: 'SpaceGrotesk',
          ),
        ),
        const SizedBox(height: 4),
        if (pct == null)
          Text(
            'Karşılaştırma için 1 ay daha gerek',
            style: TextStyle(fontSize: 12.5, color: c.textTertiary),
          )
        else
          Row(
            children: [
              Icon(
                pct >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 5),
              Text(
                '${formatPercent(pct, sign: true)}'
                '${stat.changeAbs != null ? '  ·  ${_unit.format(stat.changeAbs!, sign: true)}' : ''}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(width: 6),
              Text('3 ayda', style: TextStyle(fontSize: 12, color: c.textTertiary)),
            ],
          ),
      ],
    );
  }

  Widget _chart(AppColors c) {
    final series = widget.report.series;
    if (series.length < 2) {
      return Center(
        child: Text(
          'Grafik için yeterli veri yok.',
          style: TextStyle(fontSize: 13, color: c.textTertiary),
        ),
      );
    }
    final values = [for (final p in series) p.valueFor(_unit)];
    var minV = values.first, maxV = values.first;
    for (final v in values) {
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    final pad = (maxV - minV) < 1e-9 ? (maxV.abs() * 0.1 + 1) : (maxV - minV) * 0.15;

    return LineChart(
      LineChartData(
        minY: minV - pad,
        maxY: maxV + pad,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: c.cardBorder, strokeWidth: 1, dashArray: [4, 4]),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 26,
              getTitlesWidget: (v, meta) {
                final i = v.round();
                if (i < 0 || i >= series.length || v != i.toDouble()) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    formatMonthKey(series[i].monthKey).split(' ').first,
                    style: TextStyle(fontSize: 10.5, color: c.textTertiary),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.heroBg,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  '${formatMonthKey(series[s.spotIndex].monthKey)}\n'
                  '${_unit.format(s.y)}',
                  TextStyle(
                    color: c.onHero,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i]),
            ],
            isCurved: true,
            curveSmoothness: 0.28,
            preventCurveOverShooting: true,
            color: c.accent,
            barWidth: 2.2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, bar, index) => FlDotCirclePainter(
                radius: index == values.length - 1 ? 3.4 : 2.2,
                color: c.accent,
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: c.accent.withValues(alpha: 0.06),
            ),
          ),
        ],
      ),
    );
  }

  Widget _breakdown(AppColors c, NetWorthReport report) {
    Widget tile(String label, double value) => Expanded(
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: c.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatTRY(value),
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile('NAKİT', report.cashTry),
        const SizedBox(width: 10),
        tile('VARLIKLAR', report.assetsTry),
      ],
    );
  }

  Widget _snapshotList(AppColors c) {
    return FutureBuilder<List<NetWorthSnapshot>>(
      future: _snapshots,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Text(
            'Kayıt bulunamadı.',
            style: TextStyle(fontSize: 13, color: c.textTertiary),
          );
        }
        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: c.cardBorder),
                _snapshotRow(c, items[i]),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _snapshotRow(AppColors c, NetWorthSnapshot s) {
    final subtitle = s.source == 'live'
        ? 'Canlı değer'
        : s.isEstimated
            ? 'Yaklaşık kur ≈'
            : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatMonthKey(s.monthKey),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: c.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          Text(
            _unit.format(s.valueFor(_unit)),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
