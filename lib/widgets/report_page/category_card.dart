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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.cardBorder, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _iconBg(category),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconData(category),
                  color: _iconColor(category),
                  size: 17,
                ),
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
                        ).colorScheme.onSurface.withOpacity(0.45),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-₺ ${_fmt(amount)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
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
              backgroundColor: context.colors.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(_iconColor(category)),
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
      default:
        return Icons.category_outlined;
    }
  }

  static Color _iconBg(String cat) {
    switch (cat) {
      case 'food':
        return const Color(0xFFFEF3DC);
      case 'market':
        return const Color(0xFFE1F5EE);
      case 'transport':
        return const Color(0xFFE6F1FB);
      case 'health':
        return const Color(0xFFFCEBEB);
      case 'entertainment':
        return const Color(0xFFEEEDFE);
      case 'shopping':
        return const Color(0xFFEAF3DE);
      case 'savings':
        return const Color(0xFFFBEAF0);
      case 'creditcard':
        return const Color(0xFFF1EFE8);
      default:
        return const Color(0xFFF1EFE8);
    }
  }

  static Color _iconColor(String cat) {
    switch (cat) {
      case 'food':
        return const Color(0xFFBA7517);
      case 'market':
        return const Color(0xFF0F6E56);
      case 'transport':
        return const Color(0xFF185FA5);
      case 'health':
        return const Color(0xFFE24B4A);
      case 'entertainment':
        return const Color(0xFF534AB7);
      case 'education':
        return const Color(0xFF3B6D11);
      case 'clothing':
        return const Color(0xFF993556);
      case 'bills':
        return const Color(0xFF5F5E5A);
      default:
        return const Color(0xFF5F5E5A);
    }
  }

  static String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}
