import 'package:flutter/material.dart';
import '../../models/enums/category_enum.dart';
import '../../extensions/category_extension.dart';
import '../../theme/app_colors.dart';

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
    final categories = _filtered;

    return SizedBox(
      height: 122,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () => onSelect(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 110,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent
                      : context.colors.cardBorder,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: _color(category).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category.icon,
                      size: 28,
                      color: _color(category),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: context.colors.textPrimary,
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

  Color _color(Category category) {
    switch (category) {
      case Category.food:
        return const Color(0xFFE24B4A);
      case Category.transport:
        return const Color(0xFF0F8B6D);
      case Category.shopping:
        return const Color(0xFFB56A1E);
      case Category.health:
        return const Color(0xFFE53935);
      case Category.entertainment:
        return const Color(0xFF8E3AF7);
      case Category.salary:
        return const Color(0xFF1D9E75);
      case Category.bonus:
        return const Color(0xFF185FA5);
      case Category.creditcard:
        return const Color.fromARGB(255, 161, 136, 25);
      case Category.savings:
        return const Color.fromARGB(255, 177, 168, 61);
      case Category.other:
        return const Color.fromARGB(255, 8, 117, 226);
      default:
        return Colors.grey;
    }
  }
}
