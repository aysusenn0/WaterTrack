import 'package:intl/intl.dart';

/// Tarih ve saat ile ilgili yardımcı fonksiyonlar.
///
/// Not: Flutter'ın kendi içinde de "DateUtils" adlı bir sınıf olduğu için
/// karışıklık olmasın diye sınıfın adını "AppDateUtils" koyduk.
class AppDateUtils {
  // Veritabanına kaydedilen biçimler
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  // Ekranda gösterilecek biçimler
  static final DateFormat _displayFormat = DateFormat('dd.MM.yyyy');
  static final DateFormat _shortFormat = DateFormat('dd.MM');

  // Türkçe gün isimleri (DateTime.weekday: 1 = Pazartesi ... 7 = Pazar)
  static const List<String> _dayNames = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  /// Bugünün tarihi, örnek: "2026-11-27"
  static String today() {
    return _dateFormat.format(DateTime.now());
  }

  /// Şu anki saat, örnek: "14:35"
  static String nowTime() {
    return _timeFormat.format(DateTime.now());
  }

  /// Bugün dahil son [count] günün tarihlerini eskiden yeniye döndürür.
  /// Örnek (count = 3): ["2026-11-25", "2026-11-26", "2026-11-27"]
  static List<String> lastDays(int count) {
    final List<String> days = [];
    final DateTime now = DateTime.now();
    for (int i = count - 1; i >= 0; i--) {
      final DateTime day = DateTime(now.year, now.month, now.day - i);
      days.add(_dateFormat.format(day));
    }
    return days;
  }

  /// "2026-11-27" -> "27.11.2026"
  static String toDisplay(String date) {
    return _displayFormat.format(DateTime.parse(date));
  }

  /// "2026-11-27" -> "27.11" (grafiğin alt etiketleri için)
  static String toShort(String date) {
    return _shortFormat.format(DateTime.parse(date));
  }

  /// "2026-11-27" -> "Cuma"
  static String dayName(String date) {
    final DateTime day = DateTime.parse(date);
    return _dayNames[day.weekday - 1];
  }
}
