import 'package:flutter/material.dart';
import '../../models/ai_insight_model.dart';
import '../../theme/app_colors.dart';

class InsightCard extends StatelessWidget {
  final AiInsight insight;
  const InsightCard({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = _accent(context, insight.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppColors.radiusS),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_icon(insight.type), size: 12, color: accent),
                const SizedBox(width: 5),
                Text(
                  insight.tag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Text(
            insight.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            insight.body,
            style: TextStyle(fontSize: 13, height: 1.55, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Color _accent(BuildContext context, InsightType type) {
    final c = context.colors;
    switch (type) {
      case InsightType.warning:
        return c.expense;
      case InsightType.suggestion:
        return c.gold;
      case InsightType.positive:
        return c.income;
      case InsightType.trend:
        return c.chart[7];
    }
  }

  IconData _icon(InsightType type) {
    switch (type) {
      case InsightType.warning:
        return Icons.warning_amber_rounded;
      case InsightType.suggestion:
        return Icons.lightbulb_outline_rounded;
      case InsightType.positive:
        return Icons.check_circle_outline_rounded;
      case InsightType.trend:
        return Icons.bar_chart_rounded;
    }
  }
}
