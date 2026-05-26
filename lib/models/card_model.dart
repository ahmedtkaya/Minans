import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums/bank_enum.dart';
import 'enums/card_type_enum.dart';

class CardModel {
  final String id;
  final String lastFourDigits; // sadece son 4 hane
  final BankType bank;
  final CardType cardType;
  final DateTime createdAt;

  const CardModel({
    required this.id,
    required this.lastFourDigits,
    required this.bank,
    required this.cardType,
    required this.createdAt,
  });

  /// Maskelenmiş kart numarası — gerçek numara asla saklanmaz
  String get maskedNumber => '**** **** **** $lastFourDigits';

  factory CardModel.fromMap(String id, Map<String, dynamic> data) {
    return CardModel(
      id: id,
      lastFourDigits: data['lastFourDigits'] as String,
      bank: BankType.values.firstWhere(
        (b) => b.name == data['bank'],
        orElse: () => BankType.other,
      ),
      cardType: data['cardType'] == 'credit' ? CardType.credit : CardType.debit,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'lastFourDigits': lastFourDigits,
    'bank': bank.name,
    'cardType': cardType.name,
  };
}
