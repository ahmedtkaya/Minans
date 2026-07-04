import 'package:flutter/material.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../theme/app_colors.dart';

class TimeFilter extends StatelessWidget {
  final TimeFilterType selected;
  final ValueChanged<TimeFilterType> onChanged;

  const TimeFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _labels = {
    TimeFilterType.today: 'Bugün',
    TimeFilterType.week: 'Bu Hafta',
    TimeFilterType.month: 'Bu Ay',
    TimeFilterType.year: 'Bu Yıl',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: TimeFilterType.values.map((f) {
        final isActive = f == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: isActive ? AppColors.accent : context.colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.accent : Colors.transparent,
                  width: 0.5,
                ),
              ),
              child: Text(
                _labels[f]!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? Colors.white
                      : context.colors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
