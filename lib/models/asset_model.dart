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

  factory AssetModel.fromJson(Map<String, dynamic> j) {
    return AssetModel(
      id: j['id']?.toString() ?? '',
      type: j['type']?.toString() ?? '',
      quantity: (j['quantity'] as num?)?.toDouble() ?? 0.0,
      buyPrice: (j['buyPrice'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.parse(j['date'] as String).toLocal(),
      transactionType: j['transactionType'] == 'sell'
          ? AssetTransactionType.sell
          : AssetTransactionType.buy,
    );
  }

  /// POST /api/assets (alış) gövdesi. transactionType sunucuda 'buy' set edilir.
  Map<String, dynamic> toCreateJson() => {
        'type': type,
        'quantity': quantity,
        'buyPrice': buyPrice,
        'date': date.toUtc().toIso8601String(),
      };
}
