import 'package:flutter/material.dart';
import 'package:my_financial_v1/models/enums/time_filter_enum.dart';

import '../widgets/dashboard_page/dashboard_header.dart';
import '../widgets/dashboard_page/time_filter.dart';
import '../widgets/dashboard_page/balance_card.dart';
import '../widgets/dashboard_page/income_expense_cards.dart';
import '../widgets/dashboard_page/expense_chart.dart';
import '../widgets/dashboard_page/transaction_list.dart';
import '../widgets/report_page/filter_row.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  TimeFilterType selectedFilter = TimeFilterType.month;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    FilterRow(
                      selected: selectedFilter,
                      onChanged: (f) {
                        setState(() => selectedFilter = f);
                      },
                    ),

                    BalanceCard(),
                    IncomeExpenseCards(filter: selectedFilter),
                    // ExpenseChart(filter: selectedFilter),
                    TransactionList(),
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
