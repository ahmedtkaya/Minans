class GoalModel {
  final String id;
  final String name;
  final String type;
  final double amount;
  final String unit;
  final double buyPrice;
  final DateTime createdAt;

  GoalModel({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.unit,
    required this.buyPrice,
    required this.createdAt,
  });

  factory GoalModel.fromJson(Map<String, dynamic> j) {
    return GoalModel(
      id: j['id']?.toString() ?? '',
      name: j['name']?.toString() ?? '',
      type: j['type']?.toString() ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
      unit: j['unit']?.toString() ?? '',
      buyPrice: (j['buyPrice'] as num?)?.toDouble() ?? 0.0,
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String).toLocal()
          : DateTime.now(),
    );
  }

  /// POST /api/goals gövdesi.
  Map<String, dynamic> toCreateJson() => {
        'name': name,
        'type': type,
        'amount': amount,
        'unit': unit,
        'buyPrice': buyPrice,
      };
}
