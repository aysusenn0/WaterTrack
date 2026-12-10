/// "user_settings" tablosundaki ayar satırı.
/// Tabloda her zaman tek satır vardır ve id'si 1'dir.
class UserSettings {
  final int id;
  final int dailyGoal; // ml cinsinden günlük hedef

  UserSettings({
    this.id = 1,
    this.dailyGoal = 2000,
  });

  /// Nesneyi veritabanına yazmak için Map'e çevirir.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dailyGoal': dailyGoal,
    };
  }

  /// Veritabanından gelen satırı nesneye çevirir.
  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      id: map['id'] as int,
      dailyGoal: map['dailyGoal'] as int,
    );
  }
}
