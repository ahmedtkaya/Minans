import 'package:flutter/material.dart';
import '../../models/asset_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';

class AssetListTile extends StatelessWidget {
  final AssetModel asset;
  const AssetListTile({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isSell = asset.transactionType == AssetTransactionType.sell;
    final totalValue = asset.quantity * asset.buyPrice;
    final accentColor = isSell ? c.expense : c.income;
    final iconColor = _iconColor(context, asset.type);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _label(asset.type),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_fmtQty(asset.quantity)} ${_unit(asset.type)}',
                  style: TextStyle(fontSize: 12, color: c.textTertiary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatTRY(isSell ? -totalValue : totalValue, sign: true),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppColors.radiusS),
                ),
                child: Text(
                  isSell ? 'Satım' : 'Alım',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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

  String _fmtQty(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}
