import 'package:flutter/material.dart';
import '../models/enums/time_filter_enum.dart';
import '../services/firestore_service.dart';
import '../widgets/dashboard_page/dashboard_header.dart';
import '../widgets/report_page/filter_row.dart';
import '../widgets/report_page/trend_chart.dart';
import '../widgets/report_page/top_categories.dart';
import '../widgets/report_page/card_spending_widget.dart';
import '../widgets/report_page/category_pie_chart.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  TimeFilterType _filter = TimeFilterType.month;
  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(onAddTap: null),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    FilterRow(
                      selected: _filter,
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                    const SizedBox(height: 20),

                    CardSpendingWidget(service: _service, filter: _filter),
                    const SizedBox(height: 24),

                    // Harcama dağılımı
                    const Text(
                      'Harcama Dağılımı',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CategoryPieChart(service: _service, filter: _filter),
                    const SizedBox(height: 24),

                    // Harcama trendi
                    // const Text(
                    //   'Harcama Trendi',
                    //   style: TextStyle(
                    //     fontSize: 14,
                    //     fontWeight: FontWeight.w600,
                    //   ),
                    // ),
                    // const SizedBox(height: 12),
                    // TrendChart(service: _service, filter: _filter),
                    // const SizedBox(height: 24),

                    // En çok harcama
                    const Text(
                      'En Çok Harcama',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TopCategories(service: _service, filter: _filter),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
