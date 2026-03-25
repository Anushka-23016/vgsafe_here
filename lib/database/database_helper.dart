import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> getDb() async {
    if (_db != null) return _db!;

    final path = join(await getDatabasesPath(), 'vision_guard.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE reports(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT,
          alerts INTEGER,
          screenTime INTEGER,
          distance REAL
        )
        ''');
      },
    );

    return _db!;
  }

  // 🔥 INSERT DATA
  static Future insertReport({
    required int alerts,
    required int screenTime,
    required double distance,
  }) async {
    final db = await getDb();

    await db.insert("reports", {
      "date": DateTime.now().toIso8601String(),
      "alerts": alerts,
      "screenTime": screenTime,
      "distance": distance,
    });
  }

  // ================= DAILY =================
  static Future<Map<String, dynamic>> getDailyReport() async {
    final db = await getDb();

    final today = DateTime.now().toIso8601String().substring(0, 10);

    final data = await db.query(
      "reports",
      where: "substr(date, 1, 10) = ?",
      whereArgs: [today],
    );

    return calculateStats(data);
  }

  // ================= WEEKLY =================
  static Future<Map<String, dynamic>> getWeeklyReport() async {
    final db = await getDb();

    final weekAgo =
    DateTime.now().subtract(const Duration(days: 7)).toIso8601String();

    final data = await db.query(
      "reports",
      where: "date >= ?",
      whereArgs: [weekAgo],
    );

    return calculateStats(data);
  }

  // ================= MONTHLY =================
  static Future<Map<String, dynamic>> getMonthlyReport() async {
    final db = await getDb();

    final monthAgo =
    DateTime.now().subtract(const Duration(days: 30)).toIso8601String();

    final data = await db.query(
      "reports",
      where: "date >= ?",
      whereArgs: [monthAgo],
    );

    return calculateStats(data);
  }

  // ================= CALCULATE =================
  static Map<String, dynamic> calculateStats(List<Map<String, dynamic>> data) {
    int totalAlerts = 0;
    int totalScreenTime = 0;
    double totalDistance = 0;

    for (var item in data) {
      totalAlerts += (item["alerts"] ?? 0) as int;
      totalScreenTime += (item["screenTime"] ?? 0) as int;
      totalDistance += (item["distance"] ?? 0.0) as double;
    }

    return {
      "alerts": totalAlerts,
      "screenTime": totalScreenTime,
      "avgDistance": data.isEmpty ? 0 : totalDistance / data.length,
    };
  }
}