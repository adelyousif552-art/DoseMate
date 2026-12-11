
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDB('dose_mate.db');
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Create database tables
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dose TEXT NOT NULL,
        time TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await _createHistoryTable(db);
  }

  // Handle database upgrades
  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createHistoryTable(db);
    }
  }

  // Create history table
  Future<void> _createHistoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS medicine_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER,
        medicine_name TEXT NOT NULL,
        dose TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        taken_at TEXT NOT NULL
      )
    ''');
  }

  // =========================
  // Medicines CRUD
  // =========================

  // Insert medicine
  Future<int> insertMedicine(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert(
      'medicines',
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get all medicines
  Future<List<Map<String, dynamic>>> getMedicines() async {
    final db = await database;

    return await db.query(
      'medicines',
      orderBy: 'id DESC',
    );
  }

  // Update medicine
  Future<int> updateMedicine(
    int id,
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.update(
      'medicines',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete medicine
  Future<int> deleteMedicine(int id) async {
    final db = await database;

    return await db.delete(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // Medicine History
  // =========================

  // Insert history record
  Future<int> insertHistory(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert(
      'medicine_history',
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get all history records
  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await database;

    return await db.query(
      'medicine_history',
      orderBy: 'taken_at DESC',
    );
  }

  // Delete history record
  Future<int> deleteHistory(int id) async {
    final db = await database;

    return await db.delete(
      'medicine_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Close database connection
  Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
