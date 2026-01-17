import 'package:flutter/material.dart';

import '../features/account/account_page.dart';
import '../features/home/home_page.dart'
    show HomePage; // กัน HistoryPage โผล่มาจากไฟล์นี้
import '../features/home/history_page.dart'
    show HistoryPage; // ใช้จากไฟล์นี้เท่านั้น
import '../features/summary/nutrition_summary_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomePage(),
    NutritionSummaryPage(),
    HistoryPage(),
    AccountPage(),
  ];

  String get _title {
    switch (_index) {
      case 0:
        return 'Home';
      case 1:
        return 'Summary';
      case 2:
        return 'History';
      case 3:
        return 'Account';
      default:
        return 'MealPlanGo+';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title), centerTitle: true),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.pie_chart_outline), label: 'Summary'),
          NavigationDestination(
              icon: Icon(Icons.history_outlined), label: 'History'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }
}
