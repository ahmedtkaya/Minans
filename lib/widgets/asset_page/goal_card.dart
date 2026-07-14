import 'package:flutter/material.dart';

import '../../extensions/goal_icon_extension.dart';
import '../../models/goal_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';
import '../common/app_ui.dart';

/// Birikim ekranındaki hedef kartı — ikon, ad, biriken/hedef tutar,
/// yüzde ve ilerleme çubuğu.
class GoalCard extends StatelessWidget {
  final GoalModel goal;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GoalCard({super.key, required this.goal, this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fraction = (goal.progress / 100).clamp(0.0, 1.0);

    final card = AppCard(
      radius: AppColors.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppColors.radiusM),
                ),
                child: Icon(
                  goalIconFor(goal.icon),
                  size: 24,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '₺${formatTRY(goal.currentAmount, symbol: false)} / '
                      '₺${formatTRY(goal.targetAmount, symbol: false)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: c.textTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatPercent(goal.progress),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: c.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(c.accent),
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null && onLongPress == null) return card;
    return GestureDetector(onTap: onTap, onLongPress: onLongPress, child: card);
  }
}
