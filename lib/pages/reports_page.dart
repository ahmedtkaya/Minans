import 'package:flutter/material.dart';
import '../models/enums/time_filter_enum.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../utils/money.dart';
import '../widgets/common/app_ui.dart';
import '../widgets/report_page/card_spending_widget.dart';
import '../widgets/report_page/category_pie_chart.dart';
import '../widgets/report_page/filter_row.dart';
import '../widgets/report_page/purchasing_power_card.dart';
import '../widgets/report_page/top_categories.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> with DataRefreshMixin {
  TimeFilterType _filter = TimeFilterType.month;
  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Raporlar'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Alım gücü karnesi — zaman filtresinden bağımsız, en üstte.
                    const PurchasingPowerCard(),
                    FilterRow(
                      selected: _filter,
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                    const SizedBox(height: 14),
                    _summaryTiles(),
                    const SectionHeader(title: 'Kategori Dağılımı'),
                    CategoryPieChart(service: _service, filter: _filter),
                    const SectionHeader(title: 'En Çok Harcama'),
                    TopCategories(service: _service, filter: _filter),
                    const SectionHeader(title: 'Kart Harcamaları'),
                    CardSpendingWidget(service: _service, filter: _filter),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTiles() {
    return StreamBuilder<Map<String, double>>(
      stream: _service.getIncomeExpense(_filter),
      builder: (context, snap) {
        final income = snap.data?['income'] ?? 0.0;
        final expense = snap.data?['expense'] ?? 0.0;
        return Row(
          children: [
            Expanded(
              child: _tile('GELİR', income, context.colors.income),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _tile('GİDER', expense, context.colors.expense),
            ),
          ],
        );
      },
    );
  }

  Widget _tile(String label, double amount, Color color) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: c.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            formatTRY(amount),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
