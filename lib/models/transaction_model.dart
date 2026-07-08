class TransactionModel {
  final String id;
  final double amount;
  final String type;
  final String category;
  final String? note;
  final DateTime date;
  final String? cardId; // null => nakit

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    this.note,
    required this.date,
    this.cardId,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> j) {
    return TransactionModel(
      id: j['id']?.toString() ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
      type: j['type']?.toString() ?? 'expense',
      category: j['category']?.toString() ?? '',
      note: j['note']?.toString() ?? '',
      date: DateTime.parse(j['date'] as String).toLocal(),
      cardId: j['cardId']?.toString(),
    );
  }

  /// POST /api/transactions gövdesi.
  Map<String, dynamic> toCreateJson() => {
        'amount': amount,
        'type': type,
        'category': category,
        if (note != null) 'note': note,
        'cardId': cardId,
        'date': date.toUtc().toIso8601String(),
      };
}
