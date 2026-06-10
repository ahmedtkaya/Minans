import 'package:flutter/material.dart';
import '../../pages/add_transaction_page.dart';
import '../notifications/expense_analysis_sheet.dart';

class DashboardHeader extends StatelessWidget {
  /// Varsayılan davranış: AddTransactionPage'e gider.
  /// Farklı bir yönlendirme için [onAddTap] geçilir.
  final VoidCallback? onAddTap;

  const DashboardHeader({super.key, this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Center(
            child: Text(
              "Minans",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFACCFA3),
              ),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onAddTap ?? () => ExpenseAnalysisSheet.show(context),
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: Colors.black,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 12),

                GestureDetector(
                  onTap:
                      onAddTap ??
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddTransactionPage(),
                        ),
                      ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFACCFA3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
