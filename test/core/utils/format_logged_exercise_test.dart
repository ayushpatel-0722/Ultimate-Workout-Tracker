import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';

void main() {
  test('formatLoggedExercise formats all 8 tracking types consistently', () {
    expect(
      formatLoggedExercise(TrackingType.weightReps, [
        const SetLog(
          id: 'w1',
          exerciseLogId: 'l1',
          setNumber: 1,
          weightKg: 20,
          reps: 10,
          isWarmup: true,
        ),
        const SetLog(
          id: 's1',
          exerciseLogId: 'l1',
          setNumber: 2,
          weightKg: 40,
          reps: 10,
        ),
        const SetLog(
          id: 's2',
          exerciseLogId: 'l1',
          setNumber: 3,
          weightKg: 40,
          reps: 10,
        ),
        const SetLog(
          id: 's3',
          exerciseLogId: 'l1',
          setNumber: 4,
          weightKg: 40,
          reps: 10,
        ),
      ]),
      '3 × 10 @ 40 kg',
    );

    expect(
      formatLoggedExercise(TrackingType.repsOnly, [
        const SetLog(
          id: 'r1',
          exerciseLogId: 'l2',
          setNumber: 1,
          weightKg: 0,
          reps: 12,
        ),
        const SetLog(
          id: 'r2',
          exerciseLogId: 'l2',
          setNumber: 2,
          weightKg: 0,
          reps: 10,
        ),
      ]),
      '2 × 12 reps',
    );

    expect(
      formatLoggedExercise(TrackingType.setsTime, [
        const SetLog(
          id: 'st1',
          exerciseLogId: 'l3',
          setNumber: 1,
          weightKg: 0,
          reps: 60,
          durationSec: 60,
        ),
        const SetLog(
          id: 'st2',
          exerciseLogId: 'l3',
          setNumber: 2,
          weightKg: 0,
          reps: 45,
          durationSec: 45,
        ),
        const SetLog(
          id: 'st3',
          exerciseLogId: 'l3',
          setNumber: 3,
          weightKg: 0,
          reps: 45,
          durationSec: 45,
        ),
      ]),
      '3 sets · 1:00 / 0:45 / 0:45',
    );

    expect(
      formatLoggedExercise(TrackingType.time, [
        const SetLog(
          id: 't1',
          exerciseLogId: 'l4',
          setNumber: 1,
          weightKg: 0,
          reps: 900,
          durationSec: 900,
        ),
      ]),
      '15:00',
    );

    expect(
      formatLoggedExercise(TrackingType.treadmill, [
        const SetLog(
          id: 'tm1',
          exerciseLogId: 'l5',
          setNumber: 1,
          weightKg: 3.2,
          reps: 1500,
          durationSec: 1500,
          distanceM: 3200,
          speedKmh: 7.7,
          caloriesKcal: 260,
        ),
      ]),
      '25:00 · 3.20 km · 7.7 km/h · 260 kcal',
    );

    expect(
      formatLoggedExercise(TrackingType.elliptical, [
        const SetLog(
          id: 'el1',
          exerciseLogId: 'l6',
          setNumber: 1,
          weightKg: 0,
          reps: 1080,
          durationSec: 1080,
          level: 6,
          caloriesKcal: 190,
        ),
      ]),
      '18:00 · Level 6 · 190 kcal',
    );

    expect(
      formatLoggedExercise(TrackingType.stairClimber, [
        const SetLog(
          id: 'sc1',
          exerciseLogId: 'l7',
          setNumber: 1,
          weightKg: 0,
          reps: 600,
          durationSec: 600,
          level: 8,
          floors: 45,
          caloriesKcal: 120,
        ),
      ]),
      '10:00 · Level 8 · 45 floors · 120 kcal',
    );

    expect(
      formatLoggedExercise(TrackingType.distanceTime, [
        const SetLog(
          id: 'dt1',
          exerciseLogId: 'l8',
          setNumber: 1,
          weightKg: 5.0,
          reps: 1200,
          durationSec: 1200,
          distanceM: 5000,
        ),
      ]),
      '20:00 · 5.00 km',
    );
  });
}
