import 'package:flutter/material.dart';
import '../../models/asset_model.dart';
import '../../theme/app_colors.dart';

class AssetDetailCard extends StatelessWidget {
  final AssetModel asset;
  const AssetDetailCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isSell = asset.transactionType == AssetTransactionType.sell;
    final totalValue = asset.quantity * asset.buyPrice;
    final accentColor = isSell ? c.expense : c.income;
    final iconColor = _iconColor(context, asset.type);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Üst satır: ikon + isim + alım/satım rozeti
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppColors.radiusS),
                ),
                child: Icon(_iconData(asset.type), color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _label(asset.type),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isSell ? 'Satım' : 'Alım',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 12),

          // Detay satırları
          _detailRow(
            context,
            'Miktar',
            '${_fmtQty(asset.quantity)} ${_unit(asset.type)}',
          ),
          const SizedBox(height: 8),
          _detailRow(
            context,
            isSell ? 'Satış Fiyatı' : 'Alış Fiyatı',
            '₺ ${_fmtTl(asset.buyPrice)}',
          ),
          const SizedBox(height: 8),
          _detailRow(
            context,
            'Toplam Tutar',
            '${isSell ? '-' : '+'}₺ ${_fmtTl(totalValue)}',
            valueColor: accentColor,
            valueWeight: FontWeight.w600,
          ),
          const SizedBox(height: 8),
          _detailRow(context, 'Tarih', _fmtDate(asset.date)),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    FontWeight valueWeight = FontWeight.w500,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: context.colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: valueWeight,
            color: valueColor ?? context.colors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _label(String type) {
    switch (type) {
      case 'gold':
        return 'Altın Hesabı';
      case 'usd':
        return 'Dolar Hesabı';
      case 'eur':
        return 'Euro Hesabı';
      default:
        return type;
    }
  }

  String _unit(String type) {
    switch (type) {
      case 'gold':
        return 'gram';
      case 'usd':
        return 'USD';
      case 'eur':
        return 'EUR';
      default:
        return '';
    }
  }

  IconData _iconData(String type) {
    switch (type) {
      case 'gold':
        return Icons.savings;
      case 'usd':
        return Icons.attach_money_rounded;
      case 'eur':
        return Icons.euro_rounded;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  Color _iconColor(BuildContext context, String type) {
    final c = context.colors;
    switch (type) {
      case 'gold':
        return c.gold;
      case 'usd':
        return c.income;
      case 'eur':
        return c.chart[7];
      default:
        return c.textSecondary;
    }
  }

  String _fmtTl(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  String _fmtQty(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
