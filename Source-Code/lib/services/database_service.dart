import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/food_cost_record.dart';

/// Application-level exception thrown when a local database operation fails.
class AppDatabaseException implements Exception {
  const AppDatabaseException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// SQLite persistence service for household food cost calculations.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const String _databaseName = 'finserve.db';
  static const int _databaseVersion = 1;
  static const String calculationsTable = 'calculations';

  sqflite.Database? _database;

  /// Returns the initialized SQLite database instance.
  Future<sqflite.Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<sqflite.Database> _initDatabase() async {
    try {
      final dbPath = await sqflite.getDatabasesPath();
      final path = join(dbPath, _databaseName);

      return await sqflite.openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Unable to open the local calculations database.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while initializing local storage.',
        e,
      );
    }
  }

  Future<void> _onCreate(sqflite.Database db, int version) async {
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
    try {
      final db = await database;
      return await db.insert(
        calculationsTable,
        record.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to save calculation record.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while saving calculation record.',
        e,
      );
    }
  }

  /// Returns all saved calculations ordered newest-first.
  Future<List<FoodCostRecord>> getAllCalculations() async {
    try {
      final db = await database;
      final rows = await db.query(
        calculationsTable,
        orderBy: 'calculated_at DESC, id DESC',
      );
      return rows.map(FoodCostRecord.fromMap).toList();
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to load calculation history.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while loading calculation history.',
        e,
      );
    }
  }

  /// Retrieves a single calculation record by its [id], or `null` if not found.
  Future<FoodCostRecord?> getCalculationById(int id) async {
    try {
      final db = await database;
      final rows = await db.query(
        calculationsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return FoodCostRecord.fromMap(rows.first);
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to retrieve calculation record #$id.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while retrieving calculation record #$id.',
        e,
      );
    }
  }

  /// Returns the most recent calculation, or `null` if none exist.
  Future<FoodCostRecord?> getLatestCalculation() async {
    try {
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
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to load the latest calculation.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while loading the latest calculation.',
        e,
      );
    }
  }

  /// Deletes a calculation record by its [id] and returns the number of rows deleted.
  Future<int> deleteCalculation(int id) async {
    try {
      final db = await database;
      return await db.delete(
        calculationsTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to delete calculation record #$id.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while deleting calculation record #$id.',
        e,
      );
    }
  }

  /// Deletes all calculation records and returns the number of rows deleted.
  Future<int> deleteAllCalculations() async {
    try {
      final db = await database;
      return await db.delete(calculationsTable);
    } on AppDatabaseException {
      rethrow;
    } on sqflite.DatabaseException catch (e) {
      throw AppDatabaseException(
        'Failed to clear calculation history.',
        e,
      );
    } catch (e) {
      throw AppDatabaseException(
        'Unexpected error while clearing calculation history.',
        e,
      );
    }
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
