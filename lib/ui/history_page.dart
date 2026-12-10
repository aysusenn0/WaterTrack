import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../adapter/history_item.dart';
import '../utils/app_colors.dart';
import '../viewmodel/water_view_model.dart';

/// Geçmiş: Her günün toplamını liste halinde gösterir (en yeni gün üstte).
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final WaterViewModel vm = context.watch<WaterViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Veritabanı boşsa liste yerine bilgi mesajı göster
    if (vm.history.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.water_drop_outlined, size: 64, color: AppColors.blue),
            SizedBox(height: 12),
            Text(
              'Henüz kayıt yok',
              style: TextStyle(fontSize: 18, color: AppColors.navy),
            ),
            SizedBox(height: 4),
            Text(
              'Ana sayfadan su ekleyerek başlayabilirsin.',
              style: TextStyle(color: AppColors.grey),
            ),
          ],
        ),
      );
    }

    // ListView.builder = RecyclerView: sadece ekranda görünen satırları çizer
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: vm.history.length,
      itemBuilder: (BuildContext context, int index) {
        return HistoryItem(
          item: vm.history[index],
          dailyGoal: vm.dailyGoal,
        );
      },
    );
  }
}
