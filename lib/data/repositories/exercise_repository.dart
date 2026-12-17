import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

class ExerciseRepository {
  ExerciseRepository(this._dao);

  final ExerciseDao _dao;

  Future<List<Exercise>> getAllExercises() => _dao.getAll();

  Future<List<Exercise>> getExercisesByCategory(String categoryId) =>
      _dao.getByCategory(categoryId);

  Future<Exercise?> getExerciseById(String id) => _dao.getById(id);

  Future<void> createExercise(Exercise exercise) => _dao.insert(exercise);

  Future<int> updateExercise(Exercise exercise) => _dao.update(exercise);

  Future<int> deleteExercise(String id) => _dao.delete(id);
}
