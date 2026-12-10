/// Bir günün toplam su miktarı.
/// Bu bir tablo değildir; "SUM(amount) ... GROUP BY date" sorgusunun sonucudur.
class DailyTotal {
  final String date; // "yyyy-MM-dd"
  final int total; // o gün içilen toplam ml

  DailyTotal({
    required this.date,
    required this.total,
  });

  /// Sorgudan gelen satırı nesneye çevirir.
  factory DailyTotal.fromMap(Map<String, dynamic> map) {
    return DailyTotal(
      date: map['date'] as String,
      total: (map['total'] as num).toInt(),
    );
  }
}
