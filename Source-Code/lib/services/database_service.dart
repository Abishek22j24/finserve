import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_cost_record.dart';

/// SQLite persistence service for household food cost calculations.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const String _databaseName = 'finserve.db';
  static const int _databaseVersion = 1;
  static const String calculationsTable = 'calculations';

  Database? _database;

  /// Returns the initialized SQLite database instance.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $calculationsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        monthly_income REAL NOT NULL,
        grocery_expenses REAL NOT NULL,
        dining_expenses REAL NOT NULL,
        total_food_expenditure REAL NOT NULL,
        food_cost_ratio REAL NOT NULL,
        remaining_income REAL NOT NULL,
        calculated_at TEXT NOT NULL
      )
    ''');
  }

  /// Inserts a [FoodCostRecord] and returns the newly generated row ID.
  Future<int> insertCalculation(FoodCostRecord record) async {
    final db = await database;
    return db.insert(
      calculationsTable,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Returns all saved calculations ordered from newest to oldest.
  Future<List<FoodCostRecord>> getAllCalculations() async {
    final db = await database;
    final rows = await db.query(
      calculationsTable,
      orderBy: 'calculated_at DESC, id DESC',
    );
    return rows.map(FoodCostRecord.fromMap).toList();
  }

  /// Returns the most recent calculation, or `null` if none exist.
  Future<FoodCostRecord?> getLatestCalculation() async {
    final db = await database;
    final rows = await db.query(
      calculationsTable,
      orderBy: 'calculated_at DESC, id DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return FoodCostRecord.fromMap(rows.first);
  }

  /// Deletes a calculation record by its [id].
  Future<int> deleteCalculation(int id) async {
    final db = await database;
    return db.delete(
      calculationsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Removes all calculation records from the database.
  Future<int> clearAllCalculations() async {
    final db = await database;
    return db.delete(calculationsTable);
  }

  /// Closes the database connection.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
