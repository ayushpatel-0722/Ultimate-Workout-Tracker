import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/dao/body_dao.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';

class BodyRepository {
  BodyRepository(this._dao);

  final BodyDao _dao;

  Future<List<BodyMeasurement>> getAll() => _dao.getAll();

  Future<BodyMeasurement?> getByDate(String date) => _dao.getByDate(date);

  Future<BodyMeasurement?> getById(String id) => _dao.getById(id);

  Future<void> insert(BodyMeasurement entry) => _dao.insert(entry);

  Future<int> update(BodyMeasurement entry) => _dao.update(entry);

  Future<void> replaceByDate(BodyMeasurement entry) =>
      _dao.replaceByDate(entry);

  Future<int> delete(String id) => _dao.delete(id);

  Future<double?> latestHeight() => _dao.latestHeight();

  Future<List<({DateTime date, double value})>> getSeries(
    BodyMetric metric,
    DateTime? from,
  ) => _dao.getSeries(metric, from);
}
