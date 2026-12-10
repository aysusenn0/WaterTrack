import 'package:flutter/material.dart';

import '../data/daily_total.dart';
import '../utils/app_colors.dart';
import '../utils/date_utils.dart';

/// Geçmiş listesindeki tek bir satır (bir günün kartı).
///
/// Android'deki RecyclerView'da her satırın görünümünü Adapter/ViewHolder çizer.
/// Flutter'da ise ListView.builder her satır için bu widget'ı oluşturur.
class HistoryItem extends StatelessWidget {
  final DailyTotal item;
  final int dailyGoal;

  const HistoryItem({
    super.key,
    required this.item,
    required this.dailyGoal,
  });

  @override
  Widget build(BuildContext context) {
    final bool goalReached = item.total >= dailyGoal;

    // Çubuğun doluluk oranı (0.0 - 1.0 arası)
    double progress = 0;
    if (dailyGoal > 0) {
      progress = item.total / dailyGoal;
      if (progress > 1) {
        progress = 1;
      }
    }

    return Card(
      color: AppColors.white,
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Hedefe ulaşıldıysa tik, ulaşılmadıysa damla ikonu
                Icon(
                  goalReached ? Icons.check_circle : Icons.water_drop,
                  color: goalReached ? AppColors.navy : AppColors.blue,
                  size: 32,
                ),
                const SizedBox(width: 12),

                // Tarih ve gün adı
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateUtils.toDisplay(item.date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        AppDateUtils.dayName(item.date),
                        style: const TextStyle(color: AppColors.grey),
                      ),
                    ],
                  ),
                ),

                // Günün toplamı
                Text(
                  '${item.total} ml',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Hedefe göre doluluk çubuğu
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.lightBlue,
                color: goalReached ? AppColors.navy : AppColors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
