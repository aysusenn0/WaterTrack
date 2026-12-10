import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'user_settings.dart';

/// Veritabanını açan ve tabloları oluşturan sınıf.
/// Uygulamada tek bir örneği vardır (singleton): AppDatabase.instance
class AppDatabase {
  static const String _databaseName = 'water_track.db';
  static const int _databaseVersion = 1;

  // Tablo isimleri (diğer dosyalarda da kullanılıyor)
  static const String tableWaterIntake = 'water_intake';
  static const String tableUserSettings = 'user_settings';

  // Özel constructor: dışarıdan "AppDatabase()" ile yeni nesne oluşturulamaz
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  /// Veritabanı açık değilse açar, açıksa var olanı döndürür.
  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final String folder = await getDatabasesPath();
    final String path = join(folder, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Uygulama ilk kez açıldığında (veritabanı dosyası yokken) bir kez çalışır.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableWaterIntake (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableUserSettings (
        id INTEGER PRIMARY KEY,
        dailyGoal INTEGER NOT NULL
      )
    ''');

    // Varsayılan ayar satırı: id = 1, dailyGoal = 2000
    await db.insert(tableUserSettings, UserSettings().toMap());
  }
}
