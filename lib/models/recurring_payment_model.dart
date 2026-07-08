class RecurringPaymentModel {
  final String id;
  final String title; // örn: Maaş, Kira
  final double amount;
  final String type; // "income" | "expense"
  final DateTime createdAt;

  const RecurringPaymentModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.createdAt,
  });

  factory RecurringPaymentModel.fromJson(Map<String, dynamic> j) {
    return RecurringPaymentModel(
      id: j['id']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
      type: j['type']?.toString() ?? 'expense',
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String).toLocal()
          : DateTime.now(),
    );
  }

  /// POST /api/recurring-payments gövdesi.
  Map<String, dynamic> toCreateJson() => {
        'title': title,
        'amount': amount,
        'type': type,
      };
}
