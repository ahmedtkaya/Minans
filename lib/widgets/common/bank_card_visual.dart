import 'package:flutter/material.dart';

import '../../extensions/bank_extension.dart';
import '../../models/enums/bank_enum.dart';
import '../../models/enums/card_type_enum.dart';
import '../../theme/app_colors.dart';

enum BankCardSize { mini, full }

/// Marka renginde banka kartı görseli. Mini (yatay listede) ve full (kartlar
/// sayfası) varyantları. Banka logosu beyaz bir çipte gösterilir.
class BankCardVisual extends StatelessWidget {
  final BankType bank;
  final String last4;
  final CardType? type;
  final BankCardSize size;

  /// Değer alanı (ör. "Bakiye" + tutar). Yalnızca full varyantta gösterilir.
  final String? valueLabel;
  final String? value;
  final String? expiry;
  final VoidCallback? onTap;

  const BankCardVisual({
    super.key,
    required this.bank,
    required this.last4,
    this.type,
    this.size = BankCardSize.mini,
    this.valueLabel,
    this.value,
    this.expiry,
    this.onTap,
  });

  bool get _mini => size == BankCardSize.mini;

  @override
  Widget build(BuildContext context) {
    final brand = bank.color;
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(AppColors.radiusL),
      child: Container(
        width: _mini ? 168 : double.infinity,
        height: _mini ? 100 : 176,
        padding: EdgeInsets.all(_mini ? 14 : 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [brand, Color.lerp(brand, Colors.black, 0.28)!],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -46,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            _mini ? _miniBody() : _fullBody(),
          ],
        ),
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }

  Widget _logoChip(double s) {
    final asset = bank.logoAsset;
    return Container(
      width: s,
      height: s,
      padding: EdgeInsets.all(s * 0.16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusS),
      ),
      child: asset != null
          ? Image.asset(asset, fit: BoxFit.contain)
          : Center(
              child: Text(
                bank.label.substring(0, 1),
                style: TextStyle(
                  fontSize: s * 0.5,
                  fontWeight: FontWeight.w700,
                  color: bank.color,
                ),
              ),
            ),
    );
  }

  Widget _miniBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _logoChip(24),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                bank.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          '•••• $last4',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 2.5,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          type == CardType.credit ? 'Kredi Kartı' : 'Banka Kartı',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _fullBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _logoChip(34),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                bank.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
            ),
            if (type != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  type == CardType.credit ? 'Kredi' : 'Banka',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const Spacer(),
        Text(
          '•••• •••• •••• $last4',
          style: TextStyle(
            fontSize: 15,
            letterSpacing: 3,
            color: Colors.white.withValues(alpha: 0.92),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valueLabel ?? 'Kart',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  Text(
                    value ?? bank.label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (expiry != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Son Kullanma',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  Text(
                    expiry!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
