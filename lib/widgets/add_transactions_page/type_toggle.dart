import 'package:flutter/material.dart';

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
          color: const Color(0xFFE9E9EF),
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // TEXT BUTTONS
                Row(
                  children: [
                    _buildItem("expense", "Gider"),
                    _buildItem("income", "Gelir"),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildItem(String type, String label) {
    final isSelected = selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(type),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.black : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}