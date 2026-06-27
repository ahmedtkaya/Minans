import 'package:flutter/material.dart';
import '../models/asset_model.dart';
import '../services/firestore_service.dart';
import '../widgets/asset_page/total_assets_card.dart';
import '../widgets/asset_page/asset_list_tile.dart';
import '../widgets/asset_page/asset_summary.dart';
import '../widgets/dashboard_page/dashboard_header.dart';
import 'add_asset_page.dart';
import 'all_assets_page.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  final _summaryKey = GlobalKey<AssetSummaryRowState>();
  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(
              onAddTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddAssetPage()),
              ),
            ),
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

                  // Sadece alım kayıtları toplam varlığa dahil
                  final totalBalance = assets
                      .where(
                        (a) => a.transactionType == AssetTransactionType.buy,
                      )
                      .fold<double>(
                        0,
                        (sum, a) => sum + a.quantity * a.buyPrice,
                      );

                  final activeCount = assets
                      .where(
                        (a) => a.transactionType == AssetTransactionType.buy,
                      )
                      .map((a) => a.type)
                      .toSet()
                      .length;

                  final recentAssets = assets.take(4).toList();

                  return RefreshIndicator(
                    onRefresh: () async => _summaryKey.currentState?.refresh(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),

                          // 1. Toplam varlık kartı — aylık kar ve % canlı
                          StreamBuilder<
                            ({double monthlyProfit, double changePercent})
                          >(
                            stream: _service.getMonthlyAssetStats(),
                            builder: (context, statsSnap) {
                              final profit = statsSnap.data?.monthlyProfit ?? 0;
                              final pct = statsSnap.data?.changePercent ?? 0;
                              return TotalAssetsCard(
                                totalBalance: totalBalance,
                                changePercent: pct,
                                monthlyProfit: profit,
                                activeInvestmentCount: activeCount,
                              );
                            },
                          ),
                          const SizedBox(height: 12),

                          // 2. Anlık piyasa + birikimlerim
                          AssetSummaryRow(key: _summaryKey, assets: assets),
                          const SizedBox(height: 12),

                          // 3. Varlık detayları (max 4)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Varlık Detayları',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (assets.length > 4)
                                  GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const AllAssetsPage(),
                                      ),
                                    ),
                                    child: const Text(
                                      'Tümünü Gör',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF4A3FD4),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (assets.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Text(
                                  'Henüz varlık eklenmedi.',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withOpacity(0.4),
                                  ),
                                ),
                              ),
                            )
                          else
                            ...recentAssets.map((a) => AssetListTile(asset: a)),
                          const SizedBox(height: 16),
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
}
