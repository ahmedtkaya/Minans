import 'package:cloud_firestore/cloud_firestore.dart';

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

  factory RecurringPaymentModel.fromMap(String id, Map<String, dynamic> data) {
    return RecurringPaymentModel(
      id: id,
      title: data['title']?.toString() ?? '',
      amount: double.tryParse(data['amount']?.toString() ?? '') ?? 0.0,
      type: data['type']?.toString() ?? 'expense',
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'amount': amount,
    'type': type,
  };
}
