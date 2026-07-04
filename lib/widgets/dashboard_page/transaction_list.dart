import 'package:flutter/material.dart';
import 'package:my_financial_v1/extensions/category_extension.dart';
import '../../services/firestore_service.dart';
import '../../models/transaction_model.dart';
import 'transaction_item.dart';
import '../../theme/app_colors.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 16),
      child: Column(
        children: [
          // HEADER
          Row(
            children: [
              const Text(
                "Son İşlemler",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              // Text("Detay", style: TextStyle(color: Colors.deepPurple)),
            ],
          ),

          const SizedBox(height: 16),

          // 🔥 STREAM BUILDER
          StreamBuilder<List<TransactionModel>>(
            stream: service.watchTransactions(),
            builder: (context, snapshot) {
              // LOADING
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              // EMPTY
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(child: Text("Henüz işlem yok")),
                );
              }

              final transactions = snapshot.data!;

              // LIST
              return Column(
                children: transactions.take(5).map((tx) {
                  final isIncome = tx.type == "income";
                  final category = tx.category.toCategory();

                  return TransactionItem(
                    title: category.label,
                    subtitle: _formatDate(tx.date),
                    amount: isIncome ? "+₺${tx.amount}" : "-₺${tx.amount}",
                    isIncome: isIncome,
                    icon: category.icon,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }
}
