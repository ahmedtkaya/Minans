import 'package:flutter/material.dart';
import '../models/enums/category_enum.dart';

extension CategoryExtension on Category {
  String get label {
    switch (this) {
      case Category.food:
        return "Yemek";
      case Category.shopping:
        return "Alışveriş";
      case Category.transport:
        return "Ulaşım";
      case Category.entertainment:
        return "Eğlence";
      case Category.health:
        return "Sağlık";
      case Category.other:
        return "Diğer";
      case Category.creditcard:
        // TODO: Handle this case.
        return "Kredi Kartı Ödemesi";
      case Category.savings:
        // TODO: Handle this case.
        return "Birikim";
      case Category.salary:
        return "Maaş";
      case Category.bonus:
        return "Prim";
    }
  }

  IconData get icon {
    switch (this) {
      case Category.food:
        return Icons.restaurant;
      case Category.shopping:
        return Icons.shopping_bag;
      case Category.transport:
        return Icons.directions_car;
      case Category.entertainment:
        return Icons.movie;
      case Category.health:
        return Icons.health_and_safety;
      case Category.other:
        return Icons.category;
      case Category.creditcard:
        return Icons.credit_card;
      case Category.savings:
        return Icons.savings;
      case Category.salary:
        return Icons.money;
      case Category.bonus:
        return Icons.money_sharp;
    }
  }
}

extension CategoryParser on String {
  Category toCategory() {
    return Category.values.firstWhere(
      (e) => e.name == this,
      orElse: () => Category.other,
    );
  }

  /// Ham kategori string'i için görünüm etiketi — backend'in otomatik
  /// oluşturduğu, enum'da olmayan sistem kategorilerini de kapsar
  /// (varlık alım/satımında yaratılan işlemler).
  String get categoryLabel {
    switch (this) {
      case 'asset_sale':
        return 'Varlık Satışı';
      case 'asset_purchase':
        return 'Varlık Alımı';
      default:
        return toCategory().label;
    }
  }

  IconData get categoryIcon {
    switch (this) {
      case 'asset_sale':
        return Icons.sell_outlined;
      case 'asset_purchase':
        return Icons.diamond_outlined;
      default:
        return toCategory().icon;
    }
  }
}
