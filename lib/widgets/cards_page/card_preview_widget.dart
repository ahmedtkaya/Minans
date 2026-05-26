import 'package:flutter/material.dart';
import '../../models/enums/bank_enum.dart';
import '../../models/enums/card_type_enum.dart';
import '../../extensions/bank_extension.dart';

class CardPreviewWidget extends StatelessWidget {
  final String lastFour;
  final BankType bank;
  final CardType cardType;

  const CardPreviewWidget({
    super.key,
    required this.lastFour,
    required this.bank,
    required this.cardType,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = cardType == CardType.credit;
    final bgColor = isCredit ? const Color(0xFF4A3FD4) : bank.color;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Çip
          Container(
            width: 36,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(height: 20),

          // Kart numarası
          Text(
            '**** **** **** ${lastFour.isEmpty ? '____' : lastFour}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 20),

          // Alt satır
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bank.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              Text(
                isCredit ? 'KREDİ KARTI' : 'BANKA KARTI',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
