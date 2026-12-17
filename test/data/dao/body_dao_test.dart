import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/dao/body_dao.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late BodyDao bodyDao;

  setUp(() async {
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDatabase.database;
    bodyDao = BodyDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test(
    'unique date, NULLs preserved, replaceByDate, and getSeries skips NULLs',
    () async {
      final now = DateTime(2026, 12, 18);
      await bodyDao.insert(
        BodyMeasurement(
          id: 'b1',
          date: '2026-12-01',
          heightCm: 175,
          weightKg: 76.0,
          bodyFatPct: 22.0,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await bodyDao.insert(
        BodyMeasurement(
          id: 'b2',
          date: '2026-12-15',
          weightKg: 75.0, // heightCm and bodyFatPct are NULL
          createdAt: now,
          updatedAt: now,
        ),
      );

      final b2 = await bodyDao.getById('b2');
      expect(b2?.heightCm, isNull);
      expect(b2?.bodyFatPct, isNull);

      // replaceByDate overwrites existing date
      await bodyDao.replaceByDate(
        BodyMeasurement(
          id: 'b2_new',
          date: '2026-12-15',
          weightKg: 74.5,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final replaced = await bodyDao.getByDate('2026-12-15');
      expect(replaced?.weightKg, 74.5);

      // getSeries skips NULLs for bodyFatPct
      final fatSeries = await bodyDao.getSeries(BodyMetric.bodyFatPct, null);
      expect(fatSeries.length, 1);
      expect(fatSeries.first.value, 22.0);
    },
  );
}
