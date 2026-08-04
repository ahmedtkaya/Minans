import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class CategoryCard extends StatelessWidget {
  final String category;
  final double amount;
  final double percent;

  const CategoryCard({
    super.key,
    required this.category,
    required this.amount,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.chart[_chartIndex(category)];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppColors.radiusS),
                ),
                child: Icon(_iconData(category), color: color, size: 17),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _label(category),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '%${percent.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-₺ ${_fmt(amount)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.colors.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 4,
              backgroundColor: c.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  static String _label(String cat) {
    const map = {
      'food': 'Yemek',
      'market': 'Market',
      'transport': 'Ulaşım',
      'health': 'Sağlık',
      'entertainment': 'Eğlence',
      'education': 'Eğitim',
      'shopping': 'Alışveriş',
      'savings': 'Birikim',
      'creditcard': 'Kredi Kartı',
      'other': 'Diğer',
      'asset_sale': 'Varlık Satışı',
      'asset_purchase': 'Varlık Alımı',
    };
    return map[cat] ?? cat;
  }

  static IconData _iconData(String cat) {
    switch (cat) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'market':
        return Icons.shopping_cart_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      case 'health':
        return Icons.favorite_border_rounded;
      case 'entertainment':
        return Icons.sports_esports_outlined;
      case 'shopping':
        return Icons.shopping_bag;
      case 'savings':
        return Icons.savings;
      case 'creditcard':
        return Icons.credit_card;
      case 'asset_sale':
        return Icons.sell_outlined;
      case 'asset_purchase':
        return Icons.diamond_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  /// Kategoriyi mono grafik paletindeki (0-7) bir renge eşler.
  static int _chartIndex(String cat) {
    const map = {
      'food': 0,
      'market': 1,
      'transport': 2,
      'health': 3,
      'entertainment': 4,
      'shopping': 5,
      'savings': 6,
      'creditcard': 7,
      'education': 1,
      'other': 7,
      'asset_sale': 6,
      'asset_purchase': 4,
    };
    return map[cat] ?? (cat.hashCode.abs() % 8);
  }

  static String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}
