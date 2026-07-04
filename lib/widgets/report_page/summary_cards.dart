import 'package:flutter/material.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';

class SummaryCards extends StatelessWidget {
  final FirestoreService service;
  final TimeFilterType filter;

  const SummaryCards({super.key, required this.service, required this.filter});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, double>>(
      stream: service.getIncomeExpense(filter),
      builder: (context, snapshot) {
        final income = snapshot.data?['income'] ?? 0;
        final expense = snapshot.data?['expense'] ?? 0;

        return Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Toplam Gider',
                value: '₺ ${_fmt(expense)}',
                valueColor: AppColors.danger,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                label: 'Toplam Gelir',
                value: '₺ ${_fmt(income)}',
                valueColor: const Color(0xFF1D9E75),
              ),
            ),
          ],
        );
      },
    );
  }

  static String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
