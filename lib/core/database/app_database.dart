import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v1.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v2.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v3.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v4.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_default_routine.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';

/// SQLite database manager for `gym_tracker.db`.
class AppDatabase {
  AppDatabase({this.databaseFactoryOverride, this.customPath});

  static const String dbName = 'gym_tracker.db';
  static const int currentVersion = 4;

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
      await migrateToV2(txn);
      final now = DateTime.now();
      await SeedCategories.seed(txn, now);
      await SeedExercises.seed(txn, now);
      await SeedDefaultRoutine.seed(txn, now);
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await migrateToV2(db);
    }
    if (oldVersion < 3) {
      await migrateToV3(db);
    }
    if (oldVersion < 4) {
      await migrateToV4(db);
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
