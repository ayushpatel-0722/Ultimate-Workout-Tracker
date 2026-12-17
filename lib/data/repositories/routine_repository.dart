import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';

class RoutineRepository {
  RoutineRepository(this._dao);

  final RoutineDao _dao;

  Future<List<RoutineDay>> getAllRoutineDays() => _dao.getAllDays();

  Future<RoutineDay?> getRoutineDayByWeekday(int dayOfWeek) =>
      _dao.getDayByWeekday(dayOfWeek);

  Future<int> updateRoutineDay(RoutineDay day) => _dao.updateDay(day);

  Future<List<RoutineExercise>> getExercisesForDay(String routineDayId) =>
      _dao.getExercisesForDay(routineDayId);

  Future<void> addExerciseToDay(RoutineExercise item) =>
      _dao.insertRoutineExercise(item);

  Future<int> updateRoutineExercise(RoutineExercise item) =>
      _dao.updateRoutineExercise(item);

  Future<int> removeExerciseFromDay(String id) =>
      _dao.deleteRoutineExercise(id);
}
