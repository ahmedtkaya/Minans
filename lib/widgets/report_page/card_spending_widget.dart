import 'package:flutter/material.dart';
import '../../models/card_model.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../models/enums/bank_enum.dart';
import '../../extensions/bank_extension.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';

class CardSpendingWidget extends StatelessWidget {
  final FirestoreService service;
  final TimeFilterType filter;

  const CardSpendingWidget({
    super.key,
    required this.service,
    required this.filter,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CardModel>>(
      stream: service.getCards(),
      builder: (context, cardSnap) {
        return StreamBuilder<Map<String, double>>(
          stream: service.getExpenseByCard(filter),
          builder: (context, spendSnap) {
            if (!cardSnap.hasData || !spendSnap.hasData) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }

            final cards = cardSnap.data!;
            final spending = spendSnap.data!;

            // cardId → CardModel map
            final cardMap = {for (final c in cards) c.id: c};

            // Tüm harcama entry'lerini oluştur
            final entries = spending.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            if (entries.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Henüz harcama yok.',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
              );
            }

            final total = entries.fold(0.0, (s, e) => s + e.value);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Yatay kart scroll ────────────────────────────────────
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      final card = cardMap[e.key];
                      return _MiniCard(cardModel: card, amount: e.value);
                    },
                  ),
                ),
                const SizedBox(height: 14),
              ],
            );
          },
        );
      },
    );
  }
}

// ── Mini kart ─────────────────────────────────────────────────────────────────

class _MiniCard extends StatelessWidget {
  final CardModel? cardModel;
  final double amount;

  const _MiniCard({this.cardModel, required this.amount});

  @override
  Widget build(BuildContext context) {
    final isCash = cardModel == null;
    final bank = cardModel?.bank;

    final isCredit = cardModel?.cardType == 'credit';
    final bg = isCash
        ? const Color(0xFF888780)
        : (isCredit ? const Color(0xFF4A3FD4) : bank!.color);

    return Container(
      width: 150,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isCash
              ? Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.money_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                )
              : bank!.logoAsset != null
                  // Banka logosu; logosu olmayan banka için çip görünümü
                  ? Container(
                      width: 28,
                      height: 28,
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        bank.logoAsset!,
                        fit: BoxFit.contain,
                        cacheWidth: 112,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.account_balance_outlined,
                          size: 14,
                          color: bank.color,
                        ),
                      ),
                    )
                  : Container(
                      width: 24,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
          const Spacer(),
          Text(
            isCash ? 'Nakit' : '**** ${cardModel!.lastFourDigits}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isCash
                ? 'Kart kullanılmadı'
                : '${bank!.label} · ${isCredit ? 'Kredi' : 'Banka'}',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.75),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            '-₺ ${_fmt(amount)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper ────────────────────────────────────────────────────────────────────

String _fmt(double v) => v
    .toStringAsFixed(0)
    .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
