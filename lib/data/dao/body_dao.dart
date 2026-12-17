import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';

class BodyDao {
  BodyDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<BodyMeasurement>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('body_measurements', orderBy: 'date DESC');
    return rows.map(BodyMeasurement.fromMap).toList();
  }

  Future<BodyMeasurement?> getByDate(String date) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'body_measurements',
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BodyMeasurement.fromMap(rows.first);
  }

  Future<BodyMeasurement?> getById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'body_measurements',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BodyMeasurement.fromMap(rows.first);
  }

  Future<void> insert(BodyMeasurement entry) async {
    final db = await _appDatabase.database;
    await db.insert(
      'body_measurements',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> update(BodyMeasurement entry) async {
    final db = await _appDatabase.database;
    final updated = entry.copyWith(updatedAt: DateTime.now());
    return db.update(
      'body_measurements',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
  }

  Future<void> replaceByDate(BodyMeasurement entry) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(
        'body_measurements',
        where: 'date = ?',
        whereArgs: [entry.date],
      );
      await txn.insert(
        'body_measurements',
        entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    });
  }

  Future<int> delete(String id) async {
    final db = await _appDatabase.database;
    return db.delete('body_measurements', where: 'id = ?', whereArgs: [id]);
  }

  Future<double?> latestHeight() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'body_measurements',
      columns: ['height_cm'],
      where: 'height_cm IS NOT NULL',
      orderBy: 'date DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (rows.first['height_cm'] as num?)?.toDouble();
  }

  Future<List<({DateTime date, double value})>> getSeries(
    BodyMetric metric,
    DateTime? from,
  ) async {
    final db = await _appDatabase.database;
    final fromStr = from != null ? AppDateUtils.toIsoDate(from) : null;
    final rows = await db.query(
      'body_measurements',
      where: fromStr != null ? 'date >= ?' : null,
      whereArgs: fromStr != null ? [fromStr] : null,
      orderBy: 'date ASC',
    );
    final entries = rows.map(BodyMeasurement.fromMap).toList();
    final fallbackHeight = await latestHeight();

    final points = <({DateTime date, double value})>[];
    for (final e in entries) {
      final v = e.valueForMetric(metric, fallbackHeightCm: fallbackHeight);
      if (v != null) {
        points.add((date: e.parsedDate, value: v));
      }
    }
    return points;
  }
}
