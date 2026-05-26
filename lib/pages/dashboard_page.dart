import 'package:flutter/material.dart';
import 'package:my_financial_v1/models/enums/time_filter_enum.dart';

import '../widgets/dashboard_page/dashboard_header.dart';
import '../widgets/dashboard_page/time_filter.dart';
import '../widgets/dashboard_page/balance_card.dart';
import '../widgets/dashboard_page/income_expense_cards.dart';
import '../widgets/dashboard_page/expense_chart.dart';
import '../widgets/dashboard_page/transaction_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  TimeFilterType selectedFilter = TimeFilterType.month;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          DashboardHeader(),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TimeFilter(
                    selected: selectedFilter,
                    onChanged: (val) {
                      setState(() => selectedFilter = val);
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
    );
  }
}
