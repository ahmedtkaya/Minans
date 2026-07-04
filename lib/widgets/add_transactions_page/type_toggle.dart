import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class TypeToggle extends StatelessWidget {
  final String selectedType;
  final Function(String) onChanged;

  const TypeToggle({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return Stack(
              children: [
                // 🔥 SLIDING BACKGROUND
                AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  alignment: selectedType == "expense"
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    width: width / 2,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // TEXT BUTTONS
                Row(
                  children: [
                    _buildItem(context, "expense", "Gider"),
                    _buildItem(context, "income", "Gelir"),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, String type, String label) {
    final isSelected = selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(type),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? context.colors.textPrimary
                  : context.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}