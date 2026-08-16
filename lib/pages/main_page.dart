import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_financial_v1/pages/profile_page.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../widgets/common/top_banner.dart';
import '../widgets/dashboard_page/banner_ad_widget.dart';
import '../widgets/dashboard_page/bottom_navbar.dart';
import 'add_asset_page.dart';
import 'add_transaction_page.dart';
import 'dashboard_page.dart';
import 'reports_page.dart';
import 'savings_page.dart';

class MainPage extends StatefulWidget {
  /// Kayıt sonrası açılışta üstte "Hoşgeldiniz" mesajı gösterir.
  final bool showWelcome;

  const MainPage({super.key, this.showWelcome = false});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  // Transaction'ları dinleyip "harcama yok" akşam hatırlatmalarını senkronlar.
  StreamSubscription<List<TransactionModel>>? _txSub;

  @override
  void initState() {
    super.initState();
    if (widget.showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          TopBanner.show(context, "Minans'a Hoşgeldiniz 👋");
        }
      });
    }

    _txSub = FirestoreService().watchTransactions().listen(
      (txs) => NotificationService.syncNoSpendReminders(txs),
    );
  }

  @override
  void dispose() {
    _txSub?.cancel();
    super.dispose();
  }

  final pages = [
    const DashboardPage(),
    const ReportPage(),
    const AssetsScreen(), // 🔥 Savings sonra yapılacak
    const ProfilePage(),
  ];

  /// Ortadaki (+) FAB bağlama duyarlı: Birikim sekmesinde varlık ekle,
  /// diğer sekmelerde işlem ekle.
  void _openAdd() {
    final page = selectedIndex == 2
        ? const AddAssetPage()
        : const AddTransactionPage();
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Banner reklam yalnızca anasayfada, bottom bar'ın hemen üstünde.
          if (selectedIndex == 0) const BannerAdWidget(),
          BottomNavBar(
            selectedIndex: selectedIndex,
            onTap: (i) {
              setState(() => selectedIndex = i);
            },
            onAdd: _openAdd,
          ),
        ],
      ),
    );
  }
}
