import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';

class TrendChart extends StatefulWidget {
  final FirestoreService service;
  final TimeFilterType filter;

  const TrendChart({super.key, required this.service, required this.filter});

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<double>>(
      stream: widget.service.getExpenseTrend(widget.filter),
      builder: (context, snapshot) {
        final data = snapshot.data ?? [0, 0, 0, 0];
        final total = data.fold<double>(0, (s, v) => s + v);
        const labels = [
          'H1',
          'H2',
          'H3',
          'H4',
        ]; // buneamk kategori isimleri olacak buralar mal claude
        const colors = [
          Color(0xFFE24B4A),
          Color(0xFFBA7517),
          Color(0xFF185FA5),
          Color(0xFF0F6E56),
        ];

        final sections = data.asMap().entries.map((e) {
          final isTouched = e.key == _touched;
          final pct = total > 0 ? e.value / total * 100 : 0.0;
          return PieChartSectionData(
            value: e.value > 0 ? e.value : 0.001,
            color: colors[e.key].withOpacity(e.value > 0 ? 1 : 0),
            radius: isTouched ? 58 : 47,
            title: isTouched && e.value > 0 ? '%${pct.toStringAsFixed(0)}' : '',
            titleStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          );
        }).toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.cardBorder,
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 120,
                child: total == 0
                    ? Center(
                        child: Text(
                          'Veri yok',
                          style: TextStyle(
                            color: context.colors.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : PieChart(
                        PieChartData(
                          sections: sections,
                          centerSpaceRadius: 14,
                          sectionsSpace: 2,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                _touched = event is FlTapUpEvent
                                    ? -1
                                    : response
                                              ?.touchedSection
                                              ?.touchedSectionIndex ??
                                          -1;
                              });
                            },
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: data.asMap().entries.where((e) => e.value > 0).map((
                  e,
                ) {
                  final pct = total > 0 ? e.value / total * 100 : 0.0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors[e.key],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${labels[e.key]}  %${pct.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
