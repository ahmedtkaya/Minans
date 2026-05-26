import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFACCFA3), Color(0xFF72BAA9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 TITLE
            const Text(
              "Toplam Bakiye",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),

            const SizedBox(height: 8),

            // 🔥 BALANCE (STREAM)
            StreamBuilder<double>(
              stream: service.getTotalBalance(),
              builder: (context, snapshot) {
                final balance = snapshot.data ?? 0.0;

                final isNegative = balance < 0;

                return Text(
                  "₺${balance.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    color: isNegative
                        ? Colors
                              .red
                              .shade200 // 🔥 negatifse kırmızımsı
                        : Colors.white,
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // 🔥 ALT ROW
            Row(
              children: [
                // 📈 ICON
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.trending_up,
                    color: Colors.white,
                    size: 18,
                  ),
                ),

                const SizedBox(width: 8),

                // 📊 TEXT
                StreamBuilder<double>(
                  stream: service.getMonthlyChangePercent(),
                  builder: (context, snapshot) {
                    final percent = snapshot.data ?? 0;

                    final isPositive = percent >= 0;

                    return Row(
                      children: [
                        Icon(
                          isPositive ? Icons.trending_up : Icons.trending_down,
                          color: isPositive
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "${isPositive ? "+" : ""}${percent.toStringAsFixed(1)}% Bu Ay",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    );
                  },
                ),

                const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
