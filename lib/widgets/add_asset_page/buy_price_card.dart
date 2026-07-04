import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class BuyPriceCard extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const BuyPriceCard({
    super.key,
    required this.controller,
    this.label = 'Alış Fiyatı',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: "Alış / Satış Fiyatı",
            hintStyle: TextStyle(color: context.colors.textTertiary),
          ),
        ),
      ),
    );
  }
}
