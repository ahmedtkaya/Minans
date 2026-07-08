import 'package:flutter/material.dart';

import '../extensions/category_extension.dart';
import '../models/card_model.dart';
import '../models/enums/time_filter_enum.dart';
import '../models/transaction_model.dart';
import '../services/auth_service.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../utils/money.dart';
import '../widgets/common/app_ui.dart';
import '../widgets/common/bank_card_visual.dart';
import '../widgets/report_page/filter_row.dart';
import 'all_assets_page.dart';
import 'cards_page.dart';
import 'notification_page.dart';
import 'profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with DataRefreshMixin {
  final _service = FirestoreService();
  TimeFilterType _filter = TimeFilterType.month;
  bool _hideBalance = false;

  DateTime get _startDate {
    final now = DateTime.now();
    switch (_filter) {
      case TimeFilterType.today:
        return DateTime(now.year, now.month, now.day);
      case TimeFilterType.week:
        return now.subtract(Duration(days: now.weekday - 1));
      case TimeFilterType.month:
        return DateTime(now.year, now.month, 1);
      case TimeFilterType.year:
        return DateTime(now.year, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _GreetingHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _balanceHero(),
                    const SizedBox(height: 16),
                    FilterRow(
                      selected: _filter,
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                    _cardsSection(),
                    const SizedBox(height: 14),
                    _assetsStrip(),
                    SectionHeader(title: 'Son İşlemler'),
                    _transactions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero: toplam bakiye + bu ay gelir/gider ───────────────────────────────
  Widget _balanceHero() {
    final c = context.colors;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Toplam Bakiye',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: c.onHero.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _hideBalance = !_hideBalance),
                child: Icon(
                  _hideBalance
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: c.onHero.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          StreamBuilder<double>(
            stream: _service.getTotalBalance(),
            builder: (context, snap) {
              final balance = snap.data ?? 0.0;
              return Text(
                _hideBalance ? '••••••' : formatTRY(balance),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          StreamBuilder<Map<String, double>>(
            stream: _service.getIncomeExpense(TimeFilterType.month),
            builder: (context, snap) {
              final income = snap.data?['income'] ?? 0.0;
              final expense = snap.data?['expense'] ?? 0.0;
              return Row(
                children: [
                  _heroStat(Icons.arrow_downward_rounded, 'Gelir · bu ay',
                      formatTRY(income)),
                  const SizedBox(width: 18),
                  _heroStat(Icons.arrow_upward_rounded, 'Gider · bu ay',
                      formatTRY(expense)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String label, String value) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: c.onHero.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: c.onHero),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: c.onHero.withValues(alpha: 0.65),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }

  // ── Kartlarım ─────────────────────────────────────────────────────────────
  Widget _cardsSection() {
    return StreamBuilder<List<CardModel>>(
      stream: _service.getCards(),
      builder: (context, snap) {
        final cards = snap.data ?? [];
        if (cards.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Kartlarım',
              actionLabel: 'Tümü',
              onAction: () => _push(const CardsPage()),
            ),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cards.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final card = cards[i];
                  return BankCardVisual(
                    bank: card.bank,
                    last4: card.lastFourDigits,
                    type: card.cardType,
                    onTap: () => _push(const CardsPage()),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Varlıklar şeridi ──────────────────────────────────────────────────────
  Widget _assetsStrip() {
    final c = context.colors;
    return GestureDetector(
      onTap: () => _push(const AllAssetsPage()),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: c.accentSoft,
          borderRadius: BorderRadius.circular(AppColors.radiusM),
        ),
        child: Row(
          children: [
            Icon(Icons.currency_exchange_rounded,
                size: 20, color: c.onAccentSoft),
            const SizedBox(width: 10),
            Text(
              'Varlıklar',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.onAccentSoft,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'USD · EUR · Altın',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.onAccentSoft.withValues(alpha: 0.75),
              ),
            ),
            const Spacer(),
            StreamBuilder<double>(
              stream: _service.getTotalAssetValue(),
              builder: (context, snap) => Text(
                formatTRY(snap.data ?? 0),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.onAccentSoft,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: c.onAccentSoft.withValues(alpha: 0.7)),
          ],
        ),
      ),
    );
  }

  // ── Son İşlemler ──────────────────────────────────────────────────────────
  Widget _transactions() {
    final c = context.colors;
    return StreamBuilder<List<TransactionModel>>(
      stream: _service.watchTransactions(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final start = _startDate;
        final txs = (snap.data ?? [])
            .where((t) => !t.date.isBefore(start))
            .take(8)
            .toList();
        if (txs.isEmpty) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppColors.radiusM),
              border: Border.all(color: c.cardBorder, width: 1.5),
            ),
            child: Text(
              'Bu aralıkta işlem yok',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: c.textTertiary),
            ),
          );
        }
        return Column(
          children: txs.map((tx) {
            final isIncome = tx.type == 'income';
            final cat = tx.category.toCategory();
            return ListRowTile(
              icon: cat.icon,
              title: cat.label,
              subtitle: _fmtDate(tx.date),
              trailing: Text(
                formatTRY(isIncome ? tx.amount : -tx.amount, sign: true),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isIncome ? c.income : c.expense,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

/// Selamlama başlığı — saat bazlı selam + kullanıcı adı + bildirim + avatar.
class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = AuthService.currentUser;
    final name = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()
        : (user?.email.split('@').first ?? 'Kullanıcı');
    final initials = _initials(name);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _greeting(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.textTertiary,
                  ),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          _iconButton(
            context,
            icon: Icons.notifications_none_rounded,
            badge: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.onAccentSoft,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
    bool badge = false,
  }) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.surface,
          shape: BoxShape.circle,
          border: Border.all(color: c.cardBorder),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 21, color: c.textSecondary),
            if (badge)
              Positioned(
                top: 1,
                right: 2,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: c.expense,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.surface, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Günaydın';
    if (h >= 12 && h < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
