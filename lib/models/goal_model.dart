/// TL bazlı birikim hedefi (`GoalOut`).
///
/// `progress` yüzdesi sunucuda hesaplanır (ör. ₺60.000 / ₺100.000 → 60.0).
class GoalModel {
  final String id;
  final String name;
  final String icon; // etiket: shield, umbrella, laptop, savings…
  final double targetAmount;
  final double currentAmount;
  final double progress;
  final bool completed;
  final DateTime createdAt;

  GoalModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.targetAmount,
    required this.currentAmount,
    required this.progress,
    required this.completed,
    required this.createdAt,
  });

  factory GoalModel.fromJson(Map<String, dynamic> j) {
    return GoalModel(
      id: j['id']?.toString() ?? '',
      name: j['name']?.toString() ?? '',
      icon: j['icon']?.toString() ?? 'savings',
      targetAmount: (j['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (j['currentAmount'] as num?)?.toDouble() ?? 0.0,
      progress: (j['progress'] as num?)?.toDouble() ?? 0.0,
      completed: j['completed'] == true,
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String).toLocal()
          : DateTime.now(),
    );
  }

  /// POST /api/goals gövdesi.
  Map<String, dynamic> toCreateJson() => {
        'name': name,
        'icon': icon,
        'targetAmount': targetAmount,
        if (currentAmount > 0) 'currentAmount': currentAmount,
      };
}
