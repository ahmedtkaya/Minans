import 'package:flutter/material.dart';
import '../../models/enums/category_enum.dart';
import '../../extensions/category_extension.dart';
import '../../theme/app_colors.dart';

/// Kategori seçici — yatay kaydırılan kartlar. Mürekkep: mono ikon,
/// seçili kart accent kenarlıklı.
class CategoryField extends StatelessWidget {
  final Category selectedCategory;
  final ValueChanged<Category> onSelect;
  final String selectedType; // "income" | "expense"

  const CategoryField({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
    required this.selectedType,
  });

  List<Category> get _filtered {
    if (selectedType == 'income') {
      return [Category.salary, Category.bonus];
    }
    return Category.values
        .where((c) => c != Category.salary && c != Category.bonus)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final categories = _filtered;

    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () => onSelect(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 96,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppColors.radiusM),
                border: Border.all(
                  color: isSelected ? c.accent : c.cardBorder,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? c.accentSoft : c.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppColors.radiusS),
                    ),
                    child: Icon(
                      category.icon,
                      size: 22,
                      color: isSelected ? c.onAccentSoft : c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: c.textPrimary,
                    ),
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
