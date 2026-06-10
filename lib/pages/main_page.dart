import 'package:flutter/material.dart';
import 'package:my_financial_v1/pages/profile_page.dart';
import '../widgets/common/top_banner.dart';
import '../widgets/dashboard_page/bottom_navbar.dart';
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
  }

  final pages = [
    const DashboardPage(),
    const ReportPage(),
    const AssetsScreen(), // 🔥 Savings sonra yapılacak
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: pages[selectedIndex],

      bottomNavigationBar: BottomNavBar(
        selectedIndex: selectedIndex,
        onTap: (i) {
          setState(() => selectedIndex = i);
        },
      ),
    );
  }
}
