import 'package:flutter/material.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../theme/app_colors.dart';

/// Zaman filtresi hapları — Mürekkep dili. Seçili: accent/onAccent,
/// boşta: surface + ince kenarlık.
class FilterRow extends StatelessWidget {
  final TimeFilterType selected;
  final ValueChanged<TimeFilterType> onChanged;

  const FilterRow({super.key, required this.selected, required this.onChanged});

  static const _labels = {
    TimeFilterType.today: 'Bugün',
    TimeFilterType.week: 'Bu Hafta',
    TimeFilterType.month: 'Bu Ay',
    TimeFilterType.year: 'Bu Yıl',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: TimeFilterType.values.map((f) {
        final isActive = f == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: isActive ? c.accent : c.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: isActive ? c.accent : c.cardBorder),
              ),
              child: Text(
                _labels[f]!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? c.onAccent : c.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
