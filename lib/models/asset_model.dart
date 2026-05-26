import 'package:cloud_firestore/cloud_firestore.dart';

enum AssetTransactionType { buy, sell }

class AssetModel {
  final String id;
  final String type;
  final double quantity;
  final double buyPrice;
  final DateTime date;
  final AssetTransactionType transactionType;

  AssetModel({
    required this.id,
    required this.type,
    required this.quantity,
    required this.buyPrice,
    required this.date,
    this.transactionType = AssetTransactionType.buy,
  });

  factory AssetModel.fromMap(String id, Map<String, dynamic> data) {
    return AssetModel(
      id: id,
      type: data['type'],
      quantity: (data['quantity'] as num).toDouble(),
      buyPrice: (data['buyPrice'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      transactionType: data['transactionType'] == 'sell'
          ? AssetTransactionType.sell
          : AssetTransactionType.buy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'quantity': quantity,
      'buyPrice': buyPrice,
      'date': date,
      'transactionType': transactionType.name,
    };
  }
}
