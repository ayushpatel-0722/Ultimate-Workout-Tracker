import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

class WorkoutRepository {
  WorkoutRepository(this._dao);

  final WorkoutDao _dao;

  Future<List<WorkoutSession>> getAllSessions() => _dao.getAllSessions();

  Future<WorkoutSession?> getSessionById(String id) => _dao.getSessionById(id);

  Future<void> createSession(WorkoutSession session) =>
      _dao.insertSession(session);

  Future<int> updateSession(WorkoutSession session) =>
      _dao.updateSession(session);

  Future<int> deleteSession(String id) => _dao.deleteSession(id);

  Future<List<ExerciseLog>> getExerciseLogs(String sessionId) =>
      _dao.getExerciseLogsForSession(sessionId);

  Future<void> addExerciseLog(ExerciseLog log) => _dao.insertExerciseLog(log);

  Future<int> updateExerciseLog(ExerciseLog log) => _dao.updateExerciseLog(log);

  Future<void> deleteExerciseLog(String id) => _dao.deleteExerciseLog(id);

  Future<List<SetLog>> getSetLogs(String exerciseLogId) =>
      _dao.getSetLogsForExerciseLog(exerciseLogId);

  Future<void> addSetLog(SetLog setLog) => _dao.insertSetLog(setLog);

  Future<int> updateSetLog(SetLog setLog) => _dao.updateSetLog(setLog);

  Future<int> deleteSetLog(String id) => _dao.deleteSetLog(id);

  Future<List<SetLog>> getLastExerciseSets(
    String exerciseId, {
    required DateTime before,
  }) =>
      _dao.getLastExerciseSets(exerciseId, before: before);
}
