import 'package:sqflite/sqflite.dart';

import 'app_database.dart';
import 'daily_total.dart';
import 'user_settings.dart';
import 'water_intake.dart';

/// DAO (Data Access Object): Tüm SQL sorguları bu sınıfta yazılır.
/// Diğer sınıflar SQL bilmek zorunda kalmaz, sadece bu fonksiyonları çağırır.
class WaterDao {
  final AppDatabase _appDatabase;

  WaterDao(this._appDatabase);

  // ---------------- water_intake tablosu ----------------

  /// Yeni bir su kaydı ekler.
  Future<void> insertIntake(WaterIntake intake) async {
    final Database db = await _appDatabase.database;
    await db.insert(AppDatabase.tableWaterIntake, intake.toMap());
  }

  /// Verilen tarihteki en son eklenen kaydı döndürür. Kayıt yoksa null döner.
  Future<WaterIntake?> getLastIntakeOfDate(String date) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tableWaterIntake,
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return WaterIntake.fromMap(rows.first);
  }

  /// id'si verilen kaydı siler.
  Future<void> deleteIntake(int id) async {
    final Database db = await _appDatabase.database;
    await db.delete(
      AppDatabase.tableWaterIntake,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Verilen tarihteki toplam ml. Hiç kayıt yoksa 0 döner.
  /// COALESCE: SUM sonucu NULL ise yerine 0 koyar (boş veritabanında çökmeyi önler).
  Future<int> getTotalForDate(String date) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) AS total '
      'FROM ${AppDatabase.tableWaterIntake} WHERE date = ?',
      [date],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Tüm günlerin toplamları, en yeni gün en üstte.
  Future<List<DailyTotal>> getAllDailyTotals() async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      'SELECT date, SUM(amount) AS total '
      'FROM ${AppDatabase.tableWaterIntake} '
      'GROUP BY date ORDER BY date DESC',
    );

    final List<DailyTotal> result = [];
    for (final Map<String, dynamic> row in rows) {
      result.add(DailyTotal.fromMap(row));
    }
    return result;
  }

  /// [startDate] ve sonrasındaki günlerin toplamları, eskiden yeniye.
  /// Not: Sadece kaydı olan günler gelir; kaydı olmayan günler listede yoktur.
  Future<List<DailyTotal>> getDailyTotalsFrom(String startDate) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      'SELECT date, SUM(amount) AS total '
      'FROM ${AppDatabase.tableWaterIntake} '
      'WHERE date >= ? GROUP BY date ORDER BY date ASC',
      [startDate],
    );

    final List<DailyTotal> result = [];
    for (final Map<String, dynamic> row in rows) {
      result.add(DailyTotal.fromMap(row));
    }
    return result;
  }

  // ---------------- user_settings tablosu ----------------

  /// Günlük hedefi okur. Satır bir şekilde yoksa varsayılan 2000 döner.
  Future<int> getDailyGoal() async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tableUserSettings,
      where: 'id = ?',
      whereArgs: [1],
    );

    if (rows.isEmpty) {
      return UserSettings().dailyGoal;
    }
    return UserSettings.fromMap(rows.first).dailyGoal;
  }

  /// Günlük hedefi kaydeder. id = 1 satırı varsa üzerine yazar, yoksa ekler.
  Future<void> updateDailyGoal(int goal) async {
    final Database db = await _appDatabase.database;
    await db.insert(
      AppDatabase.tableUserSettings,
      UserSettings(dailyGoal: goal).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
