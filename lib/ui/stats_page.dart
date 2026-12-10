import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/daily_total.dart';
import '../utils/app_colors.dart';
import '../utils/date_utils.dart';
import '../viewmodel/water_view_model.dart';

/// İstatistik: Son 7 günün sütun grafiği, ortalama,
/// hedefe ulaşılan gün sayısı ve en çok su içilen gün.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final WaterViewModel vm = context.watch<WaterViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // En çok su içilen günün yazısı (hiç kayıt yoksa bilgi mesajı)
    final DailyTotal? best = vm.bestDay;
    String bestDayText = 'Henüz kayıt yok';
    if (best != null) {
      bestDayText = '${AppDateUtils.dayName(best.date)} '
          '(${AppDateUtils.toShort(best.date)}) - ${best.total} ml';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- Grafik kartı ----------
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Son 7 Gün',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kesikli çizgi: günlük hedef',
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 240,
                  child: _buildChart(vm),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ---------- İstatistik kartları ----------
        _StatCard(
          icon: Icons.show_chart,
          title: 'Günlük ortalama (7 gün)',
          value: '${vm.weeklyAverage} ml',
        ),
        _StatCard(
          icon: Icons.emoji_events,
          title: 'Hedefe ulaşılan gün',
          value: '${vm.goalReachedDays} / 7',
        ),
        _StatCard(
          icon: Icons.local_drink,
          title: 'En çok su içilen gün',
          value: bestDayText,
        ),
      ],
    );
  }

  /// fl_chart ile son 7 günün sütun grafiğini oluşturur.
  Widget _buildChart(WaterViewModel vm) {
    final List<DailyTotal> days = vm.last7Days;

    // Y ekseninin üst sınırı: en yüksek gün ya da hedef (büyük olan) + %20 boşluk
    int highest = vm.dailyGoal;
    for (final DailyTotal day in days) {
      if (day.total > highest) {
        highest = day.total;
      }
    }
    final double maxY = highest * 1.2;

    // Her gün için bir sütun
    final List<BarChartGroupData> bars = [];
    for (int i = 0; i < days.length; i++) {
      final bool goalReached = days[i].total >= vm.dailyGoal;
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: days[i].total.toDouble(),
              width: 22,
              color: goalReached ? AppColors.navy : AppColors.blue,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxY,
        barGroups: bars,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(drawVerticalLine: false),

        // Hedef çizgisi (kesikli yatay çizgi)
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: vm.dailyGoal.toDouble(),
              color: AppColors.navy,
              strokeWidth: 2,
              dashArray: [6, 4],
            ),
          ],
        ),

        // Eksen yazıları: solda ml, altta tarih; üst ve sağ kapalı
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (double value, TitleMeta meta) {
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10, color: AppColors.grey),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();
                if (index < 0 || index >= days.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    AppDateUtils.toShort(days[index].date),
                    style: const TextStyle(fontSize: 11, color: AppColors.navy),
                  ),
                );
              },
            ),
          ),
        ),

        // Sütuna dokununca miktarı göster
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (BarChartGroupData group) => AppColors.navy,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} ml',
                const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// İkonlu, başlıklı tek bir istatistik kartı.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.lightBlue,
          child: Icon(icon, color: AppColors.navy),
        ),
        title: Text(
          title,
          style: const TextStyle(color: AppColors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }
}
