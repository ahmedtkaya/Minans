import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final double amount;
  final String type;
  final String category;
  final String? note;
  final DateTime date;
  final String? cardId;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    this.note,
    required this.date,
    this.cardId,
  });

  factory TransactionModel.fromMap(String id, Map<String, dynamic> data) {
    return TransactionModel(
      id: id,
      amount: (data['amount'] as num).toDouble(),
      type: data['type'] ?? "expense",
      category: data['category'] ?? "",
      note: data['note'] ?? "",
      date: (data['date'] as Timestamp).toDate(),
      cardId: data['cardId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'date': date,
      if (cardId != null) 'cardId': cardId,
    };
  }
}
