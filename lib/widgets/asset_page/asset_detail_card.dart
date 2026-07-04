import 'package:flutter/material.dart';
import '../../models/asset_model.dart';
import '../../theme/app_colors.dart';

class AssetDetailCard extends StatelessWidget {
  final AssetModel asset;
  const AssetDetailCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    final isSell = asset.transactionType == AssetTransactionType.sell;
    final totalValue = asset.quantity * asset.buyPrice;
    final accentColor = isSell ? AppColors.danger : const Color(0xFF1D9E75);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.12),
          width: 0.5,
        ),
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
                  color: _iconBg(asset.type),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconData(asset.type),
                  color: _iconColor(asset.type),
                  size: 22,
                ),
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
                  color: accentColor.withOpacity(0.1),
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
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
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

  Color _iconBg(String type) {
    switch (type) {
      case 'gold':
        return const Color(0xFFFEF3DC);
      case 'usd':
        return const Color(0xFFDCF5EE);
      case 'eur':
        return const Color(0xFFE6F1FB);
      default:
        return const Color(0xFFF1EFE8);
    }
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'gold':
        return const Color(0xFFBA7517);
      case 'usd':
        return const Color(0xFF0F6E56);
      case 'eur':
        return const Color(0xFF185FA5);
      default:
        return const Color(0xFF5F5E5A);
    }
  }

  String _fmtTl(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  String _fmtQty(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
