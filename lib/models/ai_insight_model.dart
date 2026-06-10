enum InsightType { warning, suggestion, positive, trend }

class AiInsight {
  final InsightType type;
  final String title;
  final String body;

  const AiInsight({
    required this.type,
    required this.title,
    required this.body,
  });

  String get tag {
    switch (type) {
      case InsightType.warning:
        return 'Dikkat';
      case InsightType.suggestion:
        return 'Öneri';
      case InsightType.positive:
        return 'İyi gidiyor';
      case InsightType.trend:
        return 'Trend';
    }
  }
}
