import 'package:flutter/material.dart';
import 'package:my_financial_v1/pages/profile_page.dart';
import '../widgets/dashboard_page/bottom_navbar.dart';
import 'dashboard_page.dart';
import 'reports_page.dart';
import 'savings_page.dart';
import 'reports_page.dart';
import 'profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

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
