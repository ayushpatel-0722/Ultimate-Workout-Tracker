import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

class HistoryRepository {
  HistoryRepository(this._workoutDao, [this._prefs]);

  final WorkoutDao _workoutDao;
  final SharedPreferences? _prefs;

  Future<List<SessionSummary>> getSessions(
    HistoryFilter filter, {
    int limit = 30,
    int offset = 0,
  }) => _workoutDao.getSessions(filter, limit: limit, offset: offset);

  Future<int> countSessions(HistoryFilter filter) =>
      _workoutDao.countSessions(filter);

  Future<Set<DateTime>> getSessionDates(DateTime month) =>
      _workoutDao.getSessionDates(month);

  Future<List<SessionSummary>> getSessionsForDate(DateTime date) =>
      _workoutDao.getSessionsForDate(date);

  Future<StreakInfo> getStreak({DateTime? todayOverride}) async {
    final streak = await _workoutDao.getStreak(todayOverride: todayOverride);
    await _prefs?.setInt(AppConstants.prefStreakDays, streak.currentStreak);
    return streak;
  }

  Future<List<StreakWeekDay>> getStreakWeekDays({DateTime? todayOverride}) =>
      _workoutDao.getStreakWeekDays(todayOverride: todayOverride);

  Future<SessionDetail?> getSessionDetail(String sessionId) =>
      _workoutDao.getSessionDetail(sessionId);

  Future<void> saveSessionEdits({
    required String sessionId,
    required DateTime startedAt,
    required DateTime completedAt,
    required String? notes,
    required List<LoggedExercise> exercises,
    required Set<String> deletedSetIds,
  }) => _workoutDao.saveSessionEdits(
    sessionId: sessionId,
    startedAt: startedAt,
    completedAt: completedAt,
    notes: notes,
    exercises: exercises,
    deletedSetIds: deletedSetIds,
  );

  Future<int> deleteSession(String id) => _workoutDao.deleteSession(id);

  Future<({List<TimelinePoint> points, Set<TimelineMetric> availableMetrics})>
  getExerciseTimeline(
    Exercise exercise,
    TimelineMetric metric,
    ProgressRange range, {
    WeightUnit unit = WeightUnit.kg,
  }) => _workoutDao.getExerciseTimeline(exercise, metric, range, unit: unit);

  Future<List<TimelineSession>> getExerciseSessions(
    Exercise exercise, {
    WeightUnit unit = WeightUnit.kg,
  }) => _workoutDao.getExerciseSessions(exercise, unit: unit);

  Future<List<({String id, String name, String categoryName})>>
  searchExerciseNames(String query) => _workoutDao.searchExerciseNames(query);
}
