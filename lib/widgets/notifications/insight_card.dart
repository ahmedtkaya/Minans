import 'package:flutter/material.dart';
import '../../models/ai_insight_model.dart';
import '../../theme/app_colors.dart';

class InsightCard extends StatelessWidget {
  final AiInsight insight;
  const InsightCard({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    final colors = _colors(insight.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_icon(insight.type), size: 12, color: colors.text),
                const SizedBox(width: 4),
                Text(
                  insight.tag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Başlık
          Text(
            insight.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),

          // Açıklama
          Text(
            insight.body,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  ({Color bg, Color text}) _colors(InsightType type) {
    switch (type) {
      case InsightType.warning:
        return (
          bg: const Color.fromARGB(255, 248, 37, 0),
          text: const Color.fromARGB(255, 255, 255, 255),
        );
      case InsightType.suggestion:
        return (
          bg: const Color.fromARGB(255, 238, 155, 12),
          text: const Color.fromARGB(255, 255, 255, 255),
        );
      case InsightType.positive:
        return (
          bg: const Color.fromARGB(255, 95, 163, 6),
          text: const Color.fromARGB(255, 255, 255, 255),
        );
      case InsightType.trend:
        return (
          bg: const Color.fromARGB(255, 8, 77, 142),
          text: const Color.fromARGB(255, 255, 255, 255),
        );
    }
  }

  IconData _icon(InsightType type) {
    switch (type) {
      case InsightType.warning:
        return Icons.trending_up_rounded;
      case InsightType.suggestion:
        return Icons.lightbulb_outline_rounded;
      case InsightType.positive:
        return Icons.check_circle_outline_rounded;
      case InsightType.trend:
        return Icons.bar_chart_rounded;
    }
  }
}
