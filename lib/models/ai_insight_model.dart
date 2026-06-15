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

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'title': title,
    'body': body,
  };

  factory AiInsight.fromMap(Map<String, dynamic> map) => AiInsight(
    type: InsightType.values.firstWhere(
      (t) => t.name == map['type'],
      orElse: () => InsightType.trend,
    ),
    title: map['title'] as String? ?? '',
    body: map['body'] as String? ?? '',
  );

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
