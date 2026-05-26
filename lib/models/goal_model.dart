import 'package:cloud_firestore/cloud_firestore.dart';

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

  factory GoalModel.fromMap(String id, Map<String, dynamic> data) {
    return GoalModel(
      id: id,
      name: data['name'],
      type: data['type'],
      amount: (data['amount'] as num).toDouble(),
      unit: data['unit'],
      buyPrice: (data['buyPrice'] as num).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'amount': amount,
      'unit': unit,
      'buyPrice': buyPrice,
      'createdAt': createdAt,
    };
  }
}