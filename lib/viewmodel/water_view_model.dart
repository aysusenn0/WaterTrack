import 'package:flutter/foundation.dart';

import '../data/daily_total.dart';
import '../data/water_repository.dart';

/// Ekranların kullandığı tüm veriyi tutan sınıf (Android'deki ViewModel gibi).
///
/// ChangeNotifier: Veri değişince notifyListeners() çağrılır ve bu sınıfı
/// dinleyen tüm ekranlar kendini otomatik yeniler (LiveData'daki observe gibi).
class WaterViewModel extends ChangeNotifier {
  final WaterRepository _repository;

  WaterViewModel(this._repository);

  // ---------------- Sabitler ----------------

  static const List<int> quickAmounts = [200, 250, 500];
  static const List<int> goalOptions = [1500, 2000, 2500, 3000];
  static const int maxCustomAmount = 2000;
  static const int minGoal = 500;
  static const int maxGoal = 10000;

  // ---------------- Ekranların okuduğu veriler ----------------

  bool isLoading = true;
  String? errorMessage;

  int todayTotal = 0;
  int dailyGoal = 2000;
  List<DailyTotal> history = [];
  List<DailyTotal> last7Days = [];

  // ---------------- Ana sayfa hesaplamaları ----------------

  /// Hedefe kalan ml (hedef aşıldıysa 0).
  int get remaining {
    final int value = dailyGoal - todayTotal;
    return value > 0 ? value : 0;
  }

  /// Yüzde (hedef aşılırsa 100'den büyük olabilir, örn. %120).
  int get percent {
    if (dailyGoal <= 0) {
      return 0;
    }
    return (todayTotal * 100 / dailyGoal).round();
  }

  /// Dairesel gösterge için 0.0 - 1.0 arası değer.
  double get progress {
    if (dailyGoal <= 0) {
      return 0;
    }
    final double value = todayTotal / dailyGoal;
    return value > 1 ? 1 : value;
  }

  // ---------------- İstatistik hesaplamaları ----------------

  /// Son 7 günün ortalaması (kaydı olmayan günler 0 sayılır).
  int get weeklyAverage {
    if (last7Days.isEmpty) {
      return 0;
    }
    int sum = 0;
    for (final DailyTotal day in last7Days) {
      sum += day.total;
    }
    return (sum / last7Days.length).round();
  }

  /// Son 7 günde hedefe ulaşılan gün sayısı.
  int get goalReachedDays {
    int count = 0;
    for (final DailyTotal day in last7Days) {
      if (day.total >= dailyGoal) {
        count++;
      }
    }
    return count;
  }

  /// Son 7 günde en çok su içilen gün. Hiç kayıt yoksa null.
  DailyTotal? get bestDay {
    DailyTotal? best;
    for (final DailyTotal day in last7Days) {
      if (day.total > 0 && (best == null || day.total > best.total)) {
        best = day;
      }
    }
    return best;
  }

  // ---------------- Veri yükleme ----------------

  /// Tüm verileri veritabanından okur ve ekranları günceller.
  Future<void> loadAll() async {
    try {
      dailyGoal = await _repository.getDailyGoal();
      todayTotal = await _repository.getTodayTotal();
      history = await _repository.getHistory();
      last7Days = await _repository.getLast7Days();
      errorMessage = null;
    } catch (e) {
      errorMessage = 'Veriler yüklenemedi: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  // ---------------- Su ekleme / silme ----------------

  /// Hazır butonlar için (+200, +250, +500).
  Future<void> addWater(int amount) async {
    await _repository.addWater(amount);
    await loadAll();
  }

  /// Özel miktar girişi. Hata varsa mesajı döndürür, başarılıysa null döner.
  Future<String?> addCustomWater(String text) async {
    final String? error = validateAmount(text);
    if (error != null) {
      return error;
    }
    await addWater(int.parse(text.trim()));
    return null;
  }

  /// Bugünün son kaydını siler. Silinecek kayıt yoksa false döner.
  Future<bool> deleteLastIntake() async {
    final bool deleted = await _repository.deleteLastIntakeOfToday();
    if (deleted) {
      await loadAll();
    }
    return deleted;
  }

  // ---------------- Ayarlar ----------------

  /// Günlük hedefi değiştirir; ana sayfa ve istatistik otomatik güncellenir.
  Future<void> updateDailyGoal(int goal) async {
    await _repository.updateDailyGoal(goal);
    await loadAll();
  }

  /// Özel hedef girişi. Hata varsa mesajı döndürür, başarılıysa null döner.
  Future<String?> updateCustomGoal(String text) async {
    final String? error = validateGoal(text);
    if (error != null) {
      return error;
    }
    await updateDailyGoal(int.parse(text.trim()));
    return null;
  }

  // ---------------- Doğrulama (validation) ----------------

  /// Su miktarı kontrolü: boş, sayı olmayan, 0, negatif ve 2000 üstü kabul edilmez.
  String? validateAmount(String text) {
    final String value = text.trim();
    if (value.isEmpty) {
      return 'Lütfen bir miktar girin';
    }
    final int? amount = int.tryParse(value);
    if (amount == null) {
      return 'Lütfen geçerli bir sayı girin';
    }
    if (amount <= 0) {
      return "Miktar 0'dan büyük olmalı";
    }
    if (amount > maxCustomAmount) {
      return 'En fazla $maxCustomAmount ml girebilirsiniz';
    }
    return null;
  }

  /// Hedef kontrolü: 500 - 10000 ml arası kabul edilir.
  String? validateGoal(String text) {
    final String value = text.trim();
    if (value.isEmpty) {
      return 'Lütfen bir hedef girin';
    }
    final int? goal = int.tryParse(value);
    if (goal == null) {
      return 'Lütfen geçerli bir sayı girin';
    }
    if (goal < minGoal || goal > maxGoal) {
      return 'Hedef $minGoal - $maxGoal ml arasında olmalı';
    }
    return null;
  }
}
