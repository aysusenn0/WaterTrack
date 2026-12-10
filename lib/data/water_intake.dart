/// "water_intake" tablosundaki tek bir su içme kaydı.
/// Örnek: 250 ml, "2026-11-27", "14:35"
class WaterIntake {
  final int? id; // Yeni kayıtta null olur, veritabanı otomatik verir
  final int amount; // ml cinsinden miktar
  final String date; // "yyyy-MM-dd"
  final String time; // "HH:mm"

  WaterIntake({
    this.id,
    required this.amount,
    required this.date,
    required this.time,
  });

  /// Nesneyi veritabanına yazmak için Map'e çevirir.
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'amount': amount,
      'date': date,
      'time': time,
    };
    // id null ise eklemiyoruz, böylece veritabanı kendisi üretir
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Veritabanından gelen satırı nesneye çevirir.
  factory WaterIntake.fromMap(Map<String, dynamic> map) {
    return WaterIntake(
      id: map['id'] as int,
      amount: map['amount'] as int,
      date: map['date'] as String,
      time: map['time'] as String,
    );
  }
}
