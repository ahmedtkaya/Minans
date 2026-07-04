import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Gider/Gelir segment kontrolü — hap biçimli, seçili segment accent.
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
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: c.surfaceVariant,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            _item(context, 'expense', 'Gider'),
            _item(context, 'income', 'Gelir'),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, String type, String label) {
    final c = context.colors;
    final isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? c.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? c.onAccent : c.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
