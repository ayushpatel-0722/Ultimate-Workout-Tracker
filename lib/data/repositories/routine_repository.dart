import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';

class RoutineRepository {
  RoutineRepository(this._dao);

  final RoutineDao _dao;

  Future<List<RoutineDay>> getAllRoutineDays() => _dao.getAllDays();

  Future<RoutineDay?> getRoutineDayByWeekday(int dayOfWeek) =>
      _dao.getDayByWeekday(dayOfWeek);

  Future<RoutineDay?> getDay(int weekday) => _dao.getDay(weekday);

  Future<int> updateRoutineDay(RoutineDay day) => _dao.updateDay(day);

  Future<void> updateSubtitle(String dayId, String subtitle) =>
      _dao.updateSubtitle(dayId, subtitle);

  Future<void> setRestDay(String dayId, bool isRestDay) =>
      _dao.setRestDay(dayId, isRestDay);

  Future<List<RoutineExercise>> getExercisesForDay(String routineDayId) =>
      _dao.getExercisesForDay(routineDayId);

  Future<List<RoutineExerciseItem>> getDayExercises(String dayId) =>
      _dao.getDayExercises(dayId);

  Future<void> addExerciseToDay(RoutineExercise item) =>
      _dao.insertRoutineExercise(item);

  Future<int> addExercises(
    String dayId,
    List<({String exerciseId, int sets})> items,
  ) => _dao.addExercises(dayId, items);

  Future<void> restoreExercise(RoutineExercise item) =>
      _dao.restoreExercise(item);

  Future<int> updateRoutineExercise(RoutineExercise item) =>
      _dao.updateRoutineExercise(item);

  Future<int> updateTargetSets(String id, int sets) =>
      _dao.updateTargetSets(id, sets);

  Future<int> removeExerciseFromDay(String id) =>
      _dao.deleteRoutineExercise(id);

  Future<void> reorder(String dayId, List<String> orderedIds) =>
      _dao.reorder(dayId, orderedIds);

  Future<void> clearDay(String dayId) => _dao.clearDay(dayId);

  Future<void> copyDay(
    String fromDayId,
    List<String> toDayIds, {
    bool replace = true,
  }) => _dao.copyDay(fromDayId, toDayIds, replace: replace);

  Future<void> applyTemplate(RoutineTemplate template) =>
      _dao.applyTemplate(template);

  Future<Map<String, int>> getCategoryExerciseCounts() =>
      _dao.getCategoryExerciseCounts();

  Future<Map<String, int>> getDayExerciseCounts() =>
      _dao.getDayExerciseCounts();
}
