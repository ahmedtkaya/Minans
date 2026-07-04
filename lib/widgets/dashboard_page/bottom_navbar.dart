import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// "Mürekkep" alt navigasyon çubuğu — 2 sekme + ortada yükseltilmiş (+) FAB +
/// 2 sekme. FAB'in işlevi bağlama göre değişir (MainPage `onAdd` verir).
class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.onAdd,
  });

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Anasayfa'),
    (
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
      label: 'Rapor',
    ),
    (
      icon: Icons.savings_outlined,
      activeIcon: Icons.savings_rounded,
      label: 'Birikim',
    ),
    (
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.navBarBg,
        border: Border(top: BorderSide(color: c.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              _tab(context, 0),
              _tab(context, 1),
              _fab(context),
              _tab(context, 2),
              _tab(context, 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final c = context.colors;
    final item = _items[index];
    final isActive = index == selectedIndex;
    final color = isActive ? c.accent : c.navBarInactive;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isActive ? item.activeIcon : item.icon, size: 24, color: color),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fab(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 72,
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -6),
          child: GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(Icons.add_rounded, color: c.onAccent, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
