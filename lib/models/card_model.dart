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

  factory CardModel.fromJson(Map<String, dynamic> j) {
    return CardModel(
      id: j['id']?.toString() ?? '',
      lastFourDigits: j['lastFourDigits']?.toString() ?? '',
      bank: BankType.values.firstWhere(
        (b) => b.name == j['bank'],
        orElse: () => BankType.other,
      ),
      cardType: j['cardType'] == 'credit' ? CardType.credit : CardType.debit,
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String).toLocal()
          : DateTime.now(),
    );
  }

  /// POST /api/cards gövdesi.
  Map<String, dynamic> toCreateJson() => {
        'lastFourDigits': lastFourDigits,
        'bank': bank.name,
        'cardType': cardType.name,
      };
}
