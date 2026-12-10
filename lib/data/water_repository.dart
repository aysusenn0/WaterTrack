import '../utils/date_utils.dart';
import 'daily_total.dart';
import 'water_dao.dart';
import 'water_intake.dart';

/// Repository: ViewModel ile DAO arasındaki aracı katman.
/// ViewModel "bugünün toplamını ver" der; tarihin hesaplanması,
/// eksik günlerin doldurulması gibi işler burada yapılır.
class WaterRepository {
  final WaterDao _dao;

  WaterRepository(this._dao);

  /// Şu anki tarih ve saatle yeni bir su kaydı ekler.
  Future<void> addWater(int amount) async {
    final WaterIntake intake = WaterIntake(
      amount: amount,
      date: AppDateUtils.today(),
      time: AppDateUtils.nowTime(),
    );
    await _dao.insertIntake(intake);
  }

  /// Bugünün son kaydını siler.
  /// Silinecek kayıt varsa true, yoksa false döner.
  Future<bool> deleteLastIntakeOfToday() async {
    final WaterIntake? last =
        await _dao.getLastIntakeOfDate(AppDateUtils.today());

    if (last == null || last.id == null) {
      return false;
    }
    await _dao.deleteIntake(last.id!);
    return true;
  }

  /// Bugün içilen toplam ml.
  Future<int> getTodayTotal() {
    return _dao.getTotalForDate(AppDateUtils.today());
  }

  /// Geçmiş ekranı için tüm günlerin toplamları (en yeni üstte).
  Future<List<DailyTotal>> getHistory() {
    return _dao.getAllDailyTotals();
  }

  /// İstatistik ekranı için son 7 gün (eskiden yeniye).
  /// Kaydı olmayan günler 0 ml olarak eklenir, böylece liste hep 7 elemanlıdır.
  Future<List<DailyTotal>> getLast7Days() async {
    final List<String> days = AppDateUtils.lastDays(7);
    final List<DailyTotal> fromDb = await _dao.getDailyTotalsFrom(days.first);

    // Veritabanından gelenleri "tarih -> toplam" şeklinde bir Map'e koy
    final Map<String, int> totalsByDate = {};
    for (final DailyTotal item in fromDb) {
      totalsByDate[item.date] = item.total;
    }

    // 7 günün her biri için toplamı bul, yoksa 0 yaz
    final List<DailyTotal> result = [];
    for (final String day in days) {
      result.add(DailyTotal(date: day, total: totalsByDate[day] ?? 0));
    }
    return result;
  }

  /// Günlük hedef (ml).
  Future<int> getDailyGoal() {
    return _dao.getDailyGoal();
  }

  /// Günlük hedefi günceller.
  Future<void> updateDailyGoal(int goal) {
    return _dao.updateDailyGoal(goal);
  }
}
