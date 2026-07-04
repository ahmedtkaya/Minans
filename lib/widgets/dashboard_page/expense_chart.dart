import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:my_financial_v1/extensions/category_extension.dart';
import '../../services/firestore_service.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../theme/app_colors.dart';

class ExpenseChart extends StatelessWidget {
  final TimeFilterType filter;

  const ExpenseChart({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: StreamBuilder<Map<String, double>>(
          stream: service.getExpenseByCategory(filter),
          builder: (context, snapshot) {
            final data = snapshot.data ?? {};

            if (data.isEmpty) {
              return const Center(child: Text("Veri yok"));
            }

            final total = data.values.fold(0.0, (previous, e) => previous + e);

            // 🎨 RENK HAVUZU
            final colors = [
              Colors.orange,
              Colors.deepPurple,
              Colors.teal,
              Colors.blue,
              Colors.red,
              Colors.green,
            ];

            final entries = data.entries.toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 HEADER
                Row(
                  children: const [
                    Text(
                      "Gider Grafiği",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Spacer(),
                    // Text(
                    //   "Detay",
                    //   style: TextStyle(
                    //     color: Colors.deepPurple,
                    //     fontWeight: FontWeight.w500,
                    //   ),
                    // ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    // 🔥 DONUT CHART
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: List.generate(entries.length, (index) {
                            final entry = entries[index];
                            final percent = (entry.value / total) * 100;

                            return PieChartSectionData(
                              value: entry.value,
                              color: colors[index % colors.length],
                              radius: 18,
                              showTitle: false,
                            );
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(width: 20),

                    // 📊 LEGEND
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(entries.length, (index) {
                        final entry = entries[index];
                        final percent = (entry.value / total) * 100;

                        return _LegendItem(
                          entry.key.toCategory().label,
                          "${percent.toStringAsFixed(0)}%",
                          colors[index % colors.length],
                        );
                      }),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// 🔹 LEGEND ITEM (AYNI KALDI)
class _LegendItem extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _LegendItem(this.title, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(title),
          const SizedBox(width: 10),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
