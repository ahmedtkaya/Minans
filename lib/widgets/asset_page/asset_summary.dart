import 'package:flutter/material.dart';
import '../../models/asset_model.dart';
import '../../services/market_price_service.dart';
import '../../theme/app_colors.dart';

class AssetSummaryRow extends StatefulWidget {
  final List<AssetModel> assets;
  const AssetSummaryRow({super.key, required this.assets});

  @override
  State<AssetSummaryRow> createState() => AssetSummaryRowState();
}

class AssetSummaryRowState extends State<AssetSummaryRow> {
  final _svc = MarketPriceService();
  MarketPrices? _prices;
  bool _loading = true;
  String? _error;

  void refresh() => _load();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _svc.fetchPrices();
      if (mounted)
        setState(() {
          _prices = p;
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString();
          _loading = false;
        });
    }
  }

  ({double qty, double cost}) _sum(String type) {
    double qty = 0, cost = 0;
    for (final a in widget.assets) {
      if (a.type == type && a.transactionType == AssetTransactionType.buy) {
        qty += a.quantity;
        cost += a.quantity * a.buyPrice;
      }
    }
    return (qty: qty, cost: cost);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Anlık Piyasa ────────────────────────────────────────────────────
          const Text(
            'Anlık Piyasa',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),

          if (_loading)
            const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_error != null)
            _ErrorRow(onRetry: _load)
          else
            Row(
              children: [
                Expanded(
                  child: _SpotCard(
                    label: 'Altın/gram',
                    price: _prices!.goldTry,
                    iconBg: context.colors.gold.withValues(alpha: 0.14),
                    iconColor: context.colors.gold,
                    icon: Icons.savings,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SpotCard(
                    label: 'USD/TRY',
                    price: _prices!.usdTry,
                    iconBg: context.colors.income.withValues(alpha: 0.14),
                    iconColor: context.colors.income,
                    icon: Icons.attach_money_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SpotCard(
                    label: 'EUR/TRY',
                    price: _prices!.eurTry,
                    iconBg: context.colors.chart[7].withValues(alpha: 0.14),
                    iconColor: context.colors.chart[7],
                    icon: Icons.euro_rounded,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 16),

          // ── Birikimlerim — her zaman görünür ────────────────────────────────
          const Text(
            'Birikimlerim',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _HoldingCard(
                  label: 'Altın',
                  qty: '${_fmtQty(_sum('gold').qty)} gram',
                  value: _prices != null
                      ? _sum('gold').qty * _prices!.goldTry
                      : null,
                  profit: _prices != null
                      ? _sum('gold').qty * _prices!.goldTry - _sum('gold').cost
                      : null,
                  iconBg: context.colors.gold.withValues(alpha: 0.14),
                  iconColor: context.colors.gold,
                  icon: Icons.savings,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HoldingCard(
                  label: 'Dolar',
                  qty: '${_fmtQty(_sum('usd').qty)} USD',
                  value: _prices != null
                      ? _sum('usd').qty * _prices!.usdTry
                      : null,
                  profit: _prices != null
                      ? _sum('usd').qty * _prices!.usdTry - _sum('usd').cost
                      : null,
                  iconBg: context.colors.income.withValues(alpha: 0.14),
                  iconColor: context.colors.income,
                  icon: Icons.attach_money_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HoldingCard(
                  label: 'Euro',
                  qty: '${_fmtQty(_sum('eur').qty)} EUR',
                  value: _prices != null
                      ? _sum('eur').qty * _prices!.eurTry
                      : null,
                  profit: _prices != null
                      ? _sum('eur').qty * _prices!.eurTry - _sum('eur').cost
                      : null,
                  iconBg: context.colors.chart[7].withValues(alpha: 0.14),
                  iconColor: context.colors.chart[7],
                  icon: Icons.euro_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _fmtQty(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

// ── Spot fiyat kartı ──────────────────────────────────────────────────────────

class _SpotCard extends StatelessWidget {
  final String label;
  final double price;
  final Color iconBg, iconColor;
  final IconData icon;

  const _SpotCard({
    required this.label,
    required this.price,
    required this.iconBg,
    required this.iconColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final priceStr = price >= 1000
        ? '₺ ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}'
        : price >= 10
        ? '₺ ${price.toStringAsFixed(2)}'
        : '₺ ${price.toStringAsFixed(3)}';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 14, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            priceStr,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Birikim kartı — prices null iken de gösterilir ────────────────────────────

class _HoldingCard extends StatelessWidget {
  final String label, qty;
  final double? value, profit; // null = fiyat henüz yüklenmedi
  final Color iconBg, iconColor;
  final IconData icon;

  const _HoldingCard({
    required this.label,
    required this.qty,
    required this.value,
    required this.profit,
    required this.iconBg,
    required this.iconColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final hasPrice = value != null && profit != null;
    final isPos = hasPrice && profit! >= 0;
    final profitColor = isPos ? context.colors.income : context.colors.expense;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 14, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            qty,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),

          // Değer — fiyat yüklenmediyse placeholder
          Text(
            hasPrice ? '₺ ${_fmtTl(value!)}' : '—',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: hasPrice
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),

          // Kar/zarar — fiyat yüklenmediyse boş satır
          if (hasPrice)
            Row(
              children: [
                Icon(
                  isPos
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 10,
                  color: profitColor,
                ),
                const SizedBox(width: 1),
                Expanded(
                  child: Text(
                    '${isPos ? '+' : ''}₺ ${_fmtTl(profit!.abs())}',
                    style: TextStyle(
                      fontSize: 10,
                      color: profitColor,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          else
            const SizedBox(height: 14),
        ],
      ),
    );
  }

  String _fmtTl(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

// ── Hata satırı ───────────────────────────────────────────────────────────────

class _ErrorRow extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorRow({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.wifi_off_rounded,
          size: 14,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Piyasa verisi alınamadı',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ),
        GestureDetector(
          onTap: onRetry,
          child: Text(
            'Yenile',
            style: TextStyle(
              fontSize: 12,
              color: context.colors.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
