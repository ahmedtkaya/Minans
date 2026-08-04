import 'package:flutter/material.dart';

import '../../extensions/purchasing_power_unit_extension.dart';
import '../../models/enums/purchasing_power_unit.dart';
import '../../theme/app_colors.dart';

/// ₺ / $ / gr segment seçici — geçiş ağ isteği atmaz, üç birimin verisi
/// tek rapor yanıtında hazırdır. Kartta ve detay sayfasında kullanılır.
class PurchasingPowerUnitSelector extends StatelessWidget {
  final PurchasingPowerUnit selected;
  final ValueChanged<PurchasingPowerUnit> onChanged;

  const PurchasingPowerUnitSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceVariant,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final u in PurchasingPowerUnit.values)
            GestureDetector(
              onTap: () => onChanged(u),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: u == selected ? c.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  u.symbol,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: u == selected ? c.onAccent : c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
