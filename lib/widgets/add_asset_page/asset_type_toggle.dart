import 'package:flutter/material.dart';
import '../../models/enums/asset_type_enum.dart';
import '../../extensions/asset_type_extension.dart';
import '../../theme/app_colors.dart';

class AssetTypeToggle extends StatelessWidget {
  final AssetType selected;
  final Function(AssetType) onChanged;

  const AssetTypeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final types = AssetType.values;
    final selectedIndex = types.indexOf(selected);
    final itemCount = types.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          final padding = 6.0;
          final indicatorWidth = (totalWidth - padding * 2) / itemCount;

          return Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Stack(
              children: [
                // Kayan arka plan
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  left: selectedIndex * indicatorWidth,
                  top: 0,
                  bottom: 0,
                  width: indicatorWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.colors.accent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                // Butonlar
                Row(
                  children: types.map((type) {
                    final isSelected = selected == type;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(type),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                type.icon,
                                size: 18,
                                color: isSelected
                                    ? context.colors.onAccent
                                    : context.colors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  color: isSelected
                                      ? context.colors.onAccent
                                      : context.colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                child: Text(type.label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
