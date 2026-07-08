import 'package:flutter/material.dart';
import '../extensions/bank_extension.dart';
import '../models/card_model.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common/bank_card_visual.dart';
import 'add_card_page.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 18, color: c.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kartlarım',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: RefreshOnData(
        builder: (context) => StreamBuilder<List<CardModel>>(
        stream: service.getCards(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final cards = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            children: [
              ...cards.map(
                (card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BankCardVisual(
                    bank: card.bank,
                    last4: card.lastFourDigits,
                    type: card.cardType,
                    size: BankCardSize.full,
                    onTap: () => _confirmDelete(context, service, card),
                  ),
                ),
              ),
              _DashedButton(
                icon: Icons.add_rounded,
                label: 'Kart Ekle',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddCardPage()),
                ),
              ),
              if (cards.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Silmek için bir karta dokunun',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: c.textTertiary),
                  ),
                ),
            ],
          );
        },
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    FirestoreService service,
    CardModel card,
  ) {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusL),
        ),
        title: Text(
          'Kartı Sil',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          '${card.bank.label} •••• ${card.lastFourDigits} kartını silmek istediğine emin misin?',
          style: TextStyle(fontSize: 14, color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('İptal', style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await service.deleteCard(card.id);
            },
            child: Text(
              'Sil',
              style: TextStyle(color: c.expense, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kesikli kenarlıklı ekle butonu (Kart Ekle, Varlık Ekle, Sabit Ödeme Ekle).
class _DashedButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashedButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppColors.radiusM),
          border: Border.all(color: c.cardBorder, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: c.textSecondary),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
