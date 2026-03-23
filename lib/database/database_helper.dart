import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {

  static Database? _database;

  static Future<Database> getDatabase() async {

    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "visionguard.db");

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          email TEXT,
          password TEXT
        )
        ''');

      },
    );

    return _database!;
  }

  static Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await getDatabase();
    return await db.insert("users", user);
  }

  static Future<List<Map<String, dynamic>>> loginUser(
      String email, String password) async {

    final db = await getDatabase();

    return await db.query(
      "users",
      where: "email=? AND password=?",
      whereArgs: [email, password],
    );
  }
}