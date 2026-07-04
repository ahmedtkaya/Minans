import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class TotalSummaryCard extends StatelessWidget {
  final double quantity;
  final double buyPrice;
  // final String unit;

  const TotalSummaryCard({
    super.key,
    required this.quantity,
    required this.buyPrice,
    // required this.unit,
  });

  double get _total => quantity * buyPrice;

  @override
  Widget build(BuildContext context) {
    final isEmpty = quantity == 0 || buyPrice == 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          // Miktar × Fiyat satırı
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Label(context, 'Miktar'),
              _Value(
                context,
                isEmpty ? '-' : '${_fmt(quantity)}',
                subtle: isEmpty,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Label(context, 'Alış Fiyatı'),
              _Value(
                context,
                isEmpty ? '-' : '₺ ${_fmt(buyPrice)}',
                subtle: isEmpty,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              thickness: 0.5,
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Toplam Değer',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                isEmpty ? '₺ 0,00' : '₺ ${_fmt(_total)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isEmpty
                      ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)
                      : context.colors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _Label(BuildContext context, String text) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
    ),
  );

  Widget _Value(BuildContext context, String text, {bool subtle = false}) =>
      Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: subtle
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.onSurface,
        ),
      );

  String _fmt(double v) => v
      .toStringAsFixed(2)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]}.');
}
