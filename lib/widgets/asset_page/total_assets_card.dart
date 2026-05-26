import 'package:flutter/material.dart';

class TotalAssetsCard extends StatelessWidget {
  final double totalBalance;
  final double changePercent;
  final double monthlyProfit;
  final int activeInvestmentCount;

  const TotalAssetsCard({
    super.key,
    required this.totalBalance,
    required this.changePercent,
    required this.monthlyProfit,
    required this.activeInvestmentCount,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = changePercent >= 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFACCFA3), Color(0xFF72BAA9)],
          // begin: Alignment.topLeft,
          // end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Toplam Varlık',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '₺ ${_formatAmount(totalBalance)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              // _PercentBadge(percent: changePercent, isPositive: isPositive),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SubCard(
                  label: 'AYLIK KAR',
                  value: '₺ ${_formatAmount(monthlyProfit)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SubCard(
                  label: 'AKTİF YATIRIM',
                  value: '$activeInvestmentCount Farklı Kur',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}

// class _PercentBadge extends StatelessWidget {
//   final double percent;
//   final bool isPositive;

//   const _PercentBadge({required this.percent, required this.isPositive});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.18),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             isPositive ? Icons.trending_up : Icons.trending_down,
//             size: 14,
//             color: Colors.white,
//           ),
//           const SizedBox(width: 4),
//           Text(
//             '%${percent.abs().toStringAsFixed(1)}',
//             style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _SubCard extends StatelessWidget {
  final String label;
  final String value;

  const _SubCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 0.5,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
