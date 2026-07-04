import 'package:flutter/material.dart';
import '../models/asset_model.dart';
import '../models/enums/asset_type_enum.dart';
import '../extensions/asset_type_extension.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/add_asset_page/asset_type_toggle.dart';
import '../widgets/add_asset_page/quantity_card.dart';
import '../widgets/add_asset_page/buy_price_card.dart';
import '../widgets/add_asset_page/asset_date_field.dart';
import '../widgets/add_asset_page/save_asset_button.dart';
import '../widgets/asset_page/bottom_total_bar.dart';

enum _TransactionMode { buy, sell }

class AddAssetPage extends StatefulWidget {
  const AddAssetPage({super.key});

  @override
  State<AddAssetPage> createState() => _AddAssetPageState();
}

class _AddAssetPageState extends State<AddAssetPage> {
  AssetType selectedType = AssetType.gold;
  _TransactionMode _mode = _TransactionMode.buy;

  final quantityController = TextEditingController();
  final priceController = TextEditingController(); // alım fiyatı
  final sellPriceController = TextEditingController(); // satım fiyatı

  DateTime selectedDate = DateTime.now();
  bool _isSaving = false;

  final _service = FirestoreService();

  @override
  void initState() {
    super.initState();
    quantityController.addListener(() => setState(() {}));
    priceController.addListener(() => setState(() {}));
    sellPriceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
    sellPriceController.dispose();
    super.dispose();
  }

  double get _quantity =>
      double.tryParse(quantityController.text.replaceAll(',', '.')) ?? 0;

  double get _buyPrice =>
      double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;

  double get _sellPrice =>
      double.tryParse(sellPriceController.text.replaceAll(',', '.')) ?? 0;

  bool get _isSell => _mode == _TransactionMode.sell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            _ModeSelector(
              mode: _mode,
              onChanged: (m) {
                setState(() {
                  _mode = m;
                  quantityController.clear();
                  priceController.clear();
                  sellPriceController.clear();
                });
              },
            ),

            const SizedBox(height: 16),

            AssetTypeToggle(
              selected: selectedType,
              onChanged: (val) => setState(() => selectedType = val),
            ),

            const SizedBox(height: 20),

            QuantityCard(controller: quantityController),

            const SizedBox(height: 12),

            // Alımda alış fiyatı, satımda satış fiyatı
            BuyPriceCard(
              controller: _isSell ? sellPriceController : priceController,
              label: _isSell ? 'Satış Fiyatı' : 'Alış Fiyatı',
            ),

            const SizedBox(height: 12),

            AssetDateField(
              selectedDate: selectedDate,
              onSelect: (date) => setState(() => selectedDate = date),
            ),

            const SizedBox(height: 20),

            if (!_isSell)
              TotalSummaryCard(quantity: _quantity, buyPrice: _buyPrice)
            else
              _SellSummaryCard(
                type: selectedType,
                quantity: _quantity,
                sellPrice: _sellPrice,
                unit: selectedType.unit,
                service: _service,
              ),

            const Spacer(),

            SaveAssetButton(onPressed: _isSaving ? null : _submit),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_quantity <= 0) {
      _showError('Miktar sıfırdan büyük olmalı');
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isSell) {
        if (_sellPrice <= 0) {
          _showError('Satış fiyatı sıfırdan büyük olmalı');
          return;
        }
        await _service.sellAsset(
          type: selectedType.name,
          sellQuantity: _quantity,
          sellPrice: _sellPrice,
        );
      } else {
        if (_buyPrice <= 0) {
          _showError('Alış fiyatı sıfırdan büyük olmalı');
          return;
        }
        await _service.addAsset(
          AssetModel(
            id: '',
            type: selectedType.name,
            quantity: _quantity,
            buyPrice: _buyPrice,
            date: selectedDate,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: context.colors.expense,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// ── Mod seçici ────────────────────────────────────────────────────────────────

class _ModeSelector extends StatelessWidget {
  final _TransactionMode mode;
  final ValueChanged<_TransactionMode> onChanged;

  const _ModeSelector({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _ModeButton(
            label: 'Alım',
            isSelected: mode == _TransactionMode.buy,
            color: context.colors.accent,
            onTap: () => onChanged(_TransactionMode.buy),
          ),
          const SizedBox(width: 10),
          _ModeButton(
            label: 'Satım',
            isSelected: mode == _TransactionMode.sell,
            color: context.colors.accent,
            onTap: () => onChanged(_TransactionMode.sell),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 0.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? context.colors.onAccent
                    : context.colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Satış özet kartı ──────────────────────────────────────────────────────────

class _SellSummaryCard extends StatelessWidget {
  final AssetType type;
  final double quantity;
  final double sellPrice;
  final String unit;
  final FirestoreService service;

  const _SellSummaryCard({
    required this.type,
    required this.quantity,
    required this.sellPrice,
    required this.unit,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AssetModel>>(
      stream: service.getAssets(),
      builder: (context, snapshot) {
        final assets = snapshot.data ?? [];
        final owned = assets
            .where(
              (a) =>
                  a.type == type.name &&
                  a.transactionType == AssetTransactionType.buy,
            )
            .fold<double>(0, (s, a) => s + a.quantity);

        final remaining = (owned - quantity).clamp(0.0, double.infinity);
        final hasError = quantity > owned && quantity > 0;

        final avgBuy = owned > 0
            ? assets
                      .where(
                        (a) =>
                            a.type == type.name &&
                            a.transactionType == AssetTransactionType.buy,
                      )
                      .fold<double>(0, (s, a) => s + a.quantity * a.buyPrice) /
                  owned
            : 0.0;

        final profit = (sellPrice - avgBuy) * quantity;
        final showProfit = quantity > 0 && sellPrice > 0 && !hasError;
        final isPos = profit >= 0;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasError
                  ? context.colors.expense.withValues(alpha: 0.4)
                  : context.colors.cardBorder,
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              _row(
                context,
                'Mevcut Miktar',
                '${_fmt(owned)} $unit',
                context.colors.textPrimary,
              ),
              const SizedBox(height: 8),
              _row(
                context,
                'Satılacak Miktar',
                quantity > 0 ? '- ${_fmt(quantity)} $unit' : '-',
                context.colors.expense,
              ),
              const SizedBox(height: 8),
              _row(
                context,
                'Ort. Alış Fiyatı',
                avgBuy > 0 ? '₺ ${_fmtPrice(avgBuy)}' : '-',
                context.colors.textSecondary,
              ),
              if (showProfit) ...[
                const SizedBox(height: 8),
                _row(
                  context,
                  'Satış Tutarı',
                  '₺ ${_fmtPrice(sellPrice * quantity)}',
                  context.colors.textPrimary,
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Divider(
                  height: 0,
                  thickness: 0.5,
                  color: context.colors.cardBorder,
                ),
              ),
              _row(
                context,
                'Kalan Miktar',
                hasError ? 'Yetersiz!' : '${_fmt(remaining)} $unit',
                hasError ? context.colors.expense : context.colors.accent,
                bold: true,
              ),
              if (showProfit) ...[
                const SizedBox(height: 8),
                _row(
                  context,
                  isPos ? 'Tahmini Kar' : 'Tahmini Zarar',
                  '${isPos ? '+' : ''}₺ ${_fmtPrice(profit)}',
                  isPos ? context.colors.income : context.colors.expense,
                  bold: true,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _row(
    BuildContext ctx,
    String label,
    String value,
    Color valueColor, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: ctx.colors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  String _fmtPrice(double v) => v
      .toStringAsFixed(2)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]}.');
}
