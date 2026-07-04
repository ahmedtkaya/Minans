import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';

class CategoryPieChart extends StatefulWidget {
  final FirestoreService service;
  final TimeFilterType filter;

  const CategoryPieChart({
    super.key,
    required this.service,
    required this.filter,
  });

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, double>>(
      stream: widget.service.getTopCategories(widget.filter),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        final sorted = data.entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final total = sorted.fold<double>(0, (s, e) => s + e.value);

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.cardBorder,
              width: 0.5,
            ),
          ),
          child: total == 0
              ? SizedBox(
                  height: 160,
                  child: Center(
                    child: Text(
                      'Veri bulunamadı.',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.colors.textTertiary,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                            PieChartData(
                              sections: _sections(sorted, total),
                              centerSpaceRadius: 52,
                              sectionsSpace: 3,
                              startDegreeOffset: -90,
                              pieTouchData: PieTouchData(
                                touchCallback: (event, response) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        response?.touchedSection == null) {
                                      _touched = -1;
                                      return;
                                    }
                                    _touched = response!
                                        .touchedSection!
                                        .touchedSectionIndex;
                                  });
                                },
                              ),
                            ),
                          ),
                          _centerInfo(sorted, total),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: sorted.asMap().entries.map((e) {
                        final pct = e.value.value / total * 100;
                        final isTouched = e.key == _touched;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: _color(e.value.key),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_label(e.value.key)} %${pct.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isTouched
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isTouched
                                    ? context.colors.textPrimary
                                    : context.colors.textSecondary,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
        );
      },
    );
  }

  List<PieChartSectionData> _sections(
    List<MapEntry<String, double>> sorted,
    double total,
  ) {
    return sorted.asMap().entries.map((e) {
      final isTouched = e.key == _touched;
      final pct = e.value.value / total * 100;
      return PieChartSectionData(
        value: e.value.value,
        color: _color(e.value.key),
        radius: isTouched ? 42 : 34,
        title: pct >= 7 ? '%${pct.toStringAsFixed(0)}' : '',
        titlePositionPercentageOffset: 0.55,
        titleStyle: TextStyle(
          fontSize: isTouched ? 13 : 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _centerInfo(List<MapEntry<String, double>> sorted, double total) {
    final showCategory = _touched >= 0 && _touched < sorted.length;
    final label = showCategory ? _label(sorted[_touched].key) : 'Toplam';
    final amount = showCategory ? sorted[_touched].value : total;
    final color = showCategory
        ? _color(sorted[_touched].key)
        : AppColors.danger;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '₺ ${_fmt(amount)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  static String _label(String cat) {
    const map = {
      'food': 'Yemek',
      'market': 'Market',
      'transport': 'Ulaşım',
      'health': 'Sağlık',
      'entertainment': 'Eğlence',
      'education': 'Eğitim',
      'shopping': 'Alışveriş',
      'savings': 'Birikim',
      'creditcard': 'Kredi Kartı',
      'other': 'Diğer',
      'asset_sale': 'Varlık Satışı',
    };
    return map[cat] ?? cat;
  }

  static Color _color(String cat) {
    switch (cat) {
      case 'food':
        return const Color(0xFFBA7517);
      case 'market':
        return const Color(0xFF0F6E56);
      case 'transport':
        return const Color(0xFF185FA5);
      case 'health':
        return const Color(0xFFE24B4A);
      case 'entertainment':
        return const Color(0xFF534AB7);
      case 'education':
        return const Color(0xFF3B6D11);
      case 'shopping':
        return const Color(0xFF993556);
      case 'savings':
        return const Color(0xFFB2386E);
      case 'creditcard':
        return const Color(0xFF7A6A4F);
      default:
        return const Color(0xFF8A8985);
    }
  }

  static String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}
