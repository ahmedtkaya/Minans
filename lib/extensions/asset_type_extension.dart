import 'package:flutter/material.dart';
import '../models/enums/asset_type_enum.dart';

extension AssetTypeExtension on AssetType {
  String get label {
    switch (this) {
      case AssetType.gold:
        return "Altın";
      case AssetType.usd:
        return "Dolar";
      case AssetType.eur:
        return "Euro";
    }
  }

  String get unit {
    switch (this) {
      case AssetType.gold:
        return "gram";
      case AssetType.usd:
        return "USD";
      case AssetType.eur:
        return "EUR";
    }
  }

  IconData get icon {
    switch (this) {
      case AssetType.gold:
        return Icons.savings;
      case AssetType.usd:
        return Icons.attach_money;
      case AssetType.eur:
        return Icons.euro;
    }
  }
}
