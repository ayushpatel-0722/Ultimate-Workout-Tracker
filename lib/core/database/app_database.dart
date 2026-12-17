import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v1.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';

/// SQLite database manager for `gym_tracker.db`.
class AppDatabase {
  AppDatabase({this.databaseFactoryOverride, this.customPath});

  static const String dbName = 'gym_tracker.db';
  static const int currentVersion = 1;

  final DatabaseFactory? databaseFactoryOverride;
  final String? customPath;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = databaseFactoryOverride ?? databaseFactory;
    final path = customPath ?? p.join(await factory.getDatabasesPath(), dbName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: currentVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      await migrateToV1(txn);
      final now = DateTime.now();
      await SeedCategories.seed(txn, now);
      await SeedExercises.seed(txn, now);
      await _seedRoutineDays(txn, now);
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future numbered migrations (v2.dart, etc.) run sequentially here.
  }

  Future<void> _seedRoutineDays(DatabaseExecutor db, DateTime now) async {
    final timestamp = now.millisecondsSinceEpoch;
    for (var day = 1; day <= 7; day++) {
      await db.insert(
        'routine_days',
        {
          'id': 'day_$day',
          'day_of_week': day,
          'name': AppDateUtils.weekdayName(day),
          'is_rest_day': day == 7 ? 1 : 0,
          'updated_at': timestamp,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
