import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../viewmodel/water_view_model.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'settings_page.dart';
import 'stats_page.dart';

/// Uygulamanın ana iskeleti: üstte başlık, ortada seçili sayfa, altta menü.
/// Android'deki "tek MainActivity + BottomNavigationView + 4 Fragment" yapısının karşılığı.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Seçili sekme (0 = Ana Sayfa)

  static const List<String> _titles = [
    'WaterTrack',
    'Geçmiş',
    'İstatistik',
    'Ayarlar',
  ];

  static const List<Widget> _pages = [
    HomePage(),
    HistoryPage(),
    StatsPage(),
    SettingsPage(),
  ];

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Sekme değişince verileri tazele (örn. gece yarısı gün değiştiyse)
    context.read<WaterViewModel>().loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
      ),
      // IndexedStack: Sayfalar silinmez, sadece seçili olan görünür.
      // Böylece sekme değiştirince yazılan metinler kaybolmaz.
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // 4 sekmede hepsinin yazısı görünsün
        currentIndex: _selectedIndex,
        onTap: _onTabSelected,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.navy,
        unselectedItemColor: AppColors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Geçmiş',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'İstatistik',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }
}
