import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../theme/app_colors.dart';

class IncomeExpenseCards extends StatelessWidget {
  final TimeFilterType filter;

  const IncomeExpenseCards({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: StreamBuilder<Map<String, double>>(
        stream: service.getIncomeExpense(filter),
        builder: (context, snapshot) {
          final income = snapshot.data?['income'] ?? 0.0;
          final expense = snapshot.data?['expense'] ?? 0.0;

          return Row(
            children: [
              Expanded(
                child: _card(
                  context,
                  title: "Gelir",
                  amount: income,
                  icon: Icons.arrow_downward,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _card(
                  context,
                  title: "Gider",
                  amount: expense,
                  icon: Icons.arrow_upward,
                  color: Colors.red,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(
    BuildContext context, {
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                "₺${amount.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
