import 'package:flutter/material.dart';

/// Sunucudaki hedef `icon` etiketini Material ikonuna eşler.
/// Hedef ekleme ekranındaki seçici de bu listeden beslenir.
const Map<String, IconData> goalIcons = {
  'savings': Icons.savings_outlined,
  'shield': Icons.shield_outlined,
  'umbrella': Icons.beach_access_outlined,
  'laptop': Icons.laptop_mac_outlined,
  'home': Icons.home_outlined,
  'car': Icons.directions_car_outlined,
  'plane': Icons.flight_outlined,
  'phone': Icons.smartphone_outlined,
  'gift': Icons.card_giftcard_outlined,
  'education': Icons.school_outlined,
  'health': Icons.favorite_outline,
  'ring': Icons.diamond_outlined,
};

/// Bilinmeyen etiketlerde varsayılan `savings` ikonuna düşer.
IconData goalIconFor(String label) =>
    goalIcons[label] ?? Icons.savings_outlined;
