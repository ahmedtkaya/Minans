import 'package:flutter/material.dart';
import '../models/asset_model.dart';
import '../models/goal_model.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/asset_page/asset_list_tile.dart';
import '../widgets/asset_page/asset_summary.dart';
import '../widgets/asset_page/goal_add_money_sheet.dart';
import '../widgets/asset_page/goal_card.dart';
import '../widgets/common/app_ui.dart';
import 'add_goal_page.dart';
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
                          AssetSummaryRow(
                            key: _summaryKey,
                            assets: assets,
                            totalBalance: totalBalance,
                            activeCount: activeCount,
                          ),
                          _goalsSection(),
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

  Widget _goalsSection() {
    return StreamBuilder<List<GoalModel>>(
      stream: _service.watchGoals(),
      builder: (context, snapshot) {
        final goals = snapshot.data ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Hedeflerim',
              actionLabel: 'Ekle',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddGoalPage()),
              ),
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const SizedBox.shrink()
            else if (goals.isEmpty)
              _emptyGoals()
            else
              ...goals.map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GoalCard(
                    goal: g,
                    onTap: () => showGoalAddMoneySheet(context, g),
                    onLongPress: () => _confirmDeleteGoal(g),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _confirmDeleteGoal(GoalModel goal) {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusL),
        ),
        title: Text(
          'Hedefi Sil',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          '"${goal.name}" hedefini silmek istediğine emin misin?',
          style: TextStyle(fontSize: 14, height: 1.5, color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('İptal', style: TextStyle(color: c.textPrimary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await _service.deleteGoal(goal.id);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: c.expense,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            child: Text('Sil', style: TextStyle(color: c.expense)),
          ),
        ],
      ),
    );
  }

  Widget _emptyGoals() {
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
        'Henüz hedef eklenmedi',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: c.textTertiary),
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
