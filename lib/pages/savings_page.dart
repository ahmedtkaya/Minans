import 'package:flutter/material.dart';
import '../models/asset_model.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../utils/money.dart';
import '../widgets/asset_page/asset_list_tile.dart';
import '../widgets/asset_page/asset_summary.dart';
import '../widgets/common/app_ui.dart';
import 'all_assets_page.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> with DataRefreshMixin {
  final _summaryKey = GlobalKey<AssetSummaryRowState>();
  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Birikim'),
            Expanded(
              child: StreamBuilder<List<AssetModel>>(
                stream: _service.getAssets(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Hata: ${snapshot.error}'));
                  }

                  final assets = snapshot.data ?? [];
                  final buys = assets.where(
                    (a) => a.transactionType == AssetTransactionType.buy,
                  );
                  final totalBalance = buys.fold<double>(
                    0,
                    (sum, a) => sum + a.quantity * a.buyPrice,
                  );
                  final activeCount = buys.map((a) => a.type).toSet().length;
                  final recentAssets = assets.take(4).toList();

                  return RefreshIndicator(
                    onRefresh: () async => _summaryKey.currentState?.refresh(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _totalCard(totalBalance, activeCount),
                          const SizedBox(height: 4),
                          AssetSummaryRow(key: _summaryKey, assets: assets),
                          SectionHeader(
                            title: 'Varlıklarım',
                            actionLabel: assets.length > 4 ? 'Tümü' : null,
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AllAssetsPage(),
                              ),
                            ),
                          ),
                          if (assets.isEmpty)
                            _emptyState()
                          else
                            ...recentAssets.map((a) => AssetListTile(asset: a)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalCard(double total, int count) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(AppColors.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Toplam Birikim',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.onAccentSoft.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatTRY(total),
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: c.onAccentSoft,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count aktif yatırım',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.onAccentSoft.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final c = context.colors;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder, width: 1.5),
      ),
      child: Text(
        'Henüz varlık eklenmedi',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: c.textTertiary),
      ),
    );
  }
}
