import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/repositories/body_repository.dart';
import 'package:ultimateworkouttracker/features/body/bloc/measurement_form_cubit.dart';

class MockBodyRepo extends Mock implements BodyRepository {}

void main() {
  late MockBodyRepo repo;
  final now = DateTime.now();

  setUpAll(() {
    registerFallbackValue(
      BodyMeasurement(
        id: 'fallback',
        date: '2026-12-18',
        weightKg: 75,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  setUp(() {
    repo = MockBodyRepo();
    when(() => repo.getAll()).thenAnswer((_) async => []);
    when(() => repo.latestHeight()).thenAnswer((_) async => null);
    when(() => repo.getByDate(any())).thenAnswer((_) async => null);
    when(() => repo.insert(any())).thenAnswer((_) async {});
    when(() => repo.replaceByDate(any())).thenAnswer((_) async {});
  });

  test('MeasurementFormCubit validates required weight and first-entry height, then handles date conflict', () async {
    final cubit = MeasurementFormCubit(bodyRepository: repo);
    await cubit.init();

    // First entry: weight and height both required
    expect(cubit.validate(), isFalse);
    expect(cubit.state.errors['weight'], 'Weight is required');
    expect(cubit.state.errors['height'], 'Height is required on first entry');

    // Out-of-range weight
    cubit.updateField('weight', '10');
    cubit.updateField('height', '175');
    expect(cubit.validate(), isFalse);
    expect(cubit.state.errors['weight'], 'Enter 20–300 kg');

    // Valid values + date conflict
    cubit.updateField('weight', '75.0');
    final todayIso = AppDateUtils.toIsoDate(cubit.state.date);
    when(() => repo.getByDate(todayIso)).thenAnswer(
      (_) async => BodyMeasurement(
        id: 'existing_1',
        date: todayIso,
        weightKg: 76.0,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final status = await cubit.save();
    expect(status, FormSaveStatus.dateConflict);
    expect(cubit.state.conflictEntryId, 'existing_1');

    // Replace
    final replaced = await cubit.save(replaceOnConflict: true);
    expect(replaced, FormSaveStatus.saved);
    verify(() => repo.replaceByDate(any())).called(1);
  });
}
