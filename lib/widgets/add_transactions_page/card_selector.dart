import 'package:flutter/material.dart';
import '../../models/card_model.dart';
import '../../extensions/bank_extension.dart';

class CardSelector extends StatelessWidget {
  final List<CardModel> cards;
  final String? selectedCardId;
  final Function(CardModel) onSelect;

  const CardSelector({
    super.key,
    required this.cards,
    required this.selectedCardId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,

        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cards.length,
        itemBuilder: (_, index) {
          final card = cards[index];

          final isSelected = selectedCardId == card.id;

          final isCredit = card.cardType.name == 'credit';

          final bgColor = isCredit ? const Color(0xFF5B4CF0) : card.bank.color;

          return GestureDetector(
            onTap: () => onSelect(card),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 170,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // üst satır: icon + seçim
                  Row(
                    children: [
                      const Icon(
                        Icons.credit_card,
                        color: Colors.white,
                        size: 16,
                      ),
                      const Spacer(),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 16,
                        ),
                    ],
                  ),

                  // banka adı
                  Text(
                    card.bank.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // alt satır: kart tipi + kart no
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isCredit ? 'KREDİ KARTI' : 'BANKA KARTI',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 9,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '**** ${card.lastFourDigits}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
