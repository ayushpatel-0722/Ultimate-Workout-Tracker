import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';

enum DistanceUnit { km, mi }

enum HeightUnit { cm, inches }

enum BmiScale { who, asian }

abstract final class MeasurementGroups {
  static const String scaleValues = 'scale_values';
  static const String segmentalFat = 'segmental_fat';
  static const String segmentalMuscle = 'segmental_muscle';
  static const String tapeUpper = 'tape_upper';
  static const String tapeLower = 'tape_lower';
  static const String heartRate = 'heart_rate';

  static const List<({String id, String label, String subtitle})> all = [
    (
      id: scaleValues,
      label: 'Scale values',
      subtitle: 'Body fat %, muscle mass, water %, visceral fat',
    ),
    (
      id: segmentalFat,
      label: 'Segmental fat',
      subtitle: 'Arms, legs, and trunk fat %',
    ),
    (
      id: segmentalMuscle,
      label: 'Segmental muscle',
      subtitle: 'Arms, legs, and trunk muscle mass',
    ),
    (
      id: tapeUpper,
      label: 'Tape — upper body',
      subtitle: 'Neck, chest, shoulders, waist, arms',
    ),
    (
      id: tapeLower,
      label: 'Tape — lower body',
      subtitle: 'Hips, thighs, calves',
    ),
    (id: heartRate, label: 'Heart rate', subtitle: 'Resting heart rate (bpm)'),
  ];

  static const Set<String> defaultIds = {
    scaleValues,
    segmentalFat,
    segmentalMuscle,
    tapeUpper,
    tapeLower,
    heartRate,
  };
}

class AppSettings extends Equatable {
  const AppSettings({
    this.weightUnit = WeightUnit.kg,
    this.distanceUnit = DistanceUnit.km,
    this.defaultRestSeconds = 90,
    this.soundAndVibration = true,
    this.autoStartWorkout = true,
    this.keepScreenOn = true,
    this.firstDayOfWeek = 1,
    this.heightUnit = HeightUnit.cm,
    this.bmiScale = BmiScale.who,
    this.bodyGoal = 'Lose fat',
    this.enabledMeasurementGroups = MeasurementGroups.defaultIds,
  });

  final WeightUnit weightUnit;
  final DistanceUnit distanceUnit;
  final int defaultRestSeconds;
  final bool soundAndVibration;
  final bool autoStartWorkout;
  final bool keepScreenOn;
  final int firstDayOfWeek; // 1=Monday, 7=Sunday, 6=Saturday
  final HeightUnit heightUnit;
  final BmiScale bmiScale;
  final String bodyGoal;
  final Set<String> enabledMeasurementGroups;

  AppSettings copyWith({
    WeightUnit? weightUnit,
    DistanceUnit? distanceUnit,
    int? defaultRestSeconds,
    bool? soundAndVibration,
    bool? autoStartWorkout,
    bool? keepScreenOn,
    int? firstDayOfWeek,
    HeightUnit? heightUnit,
    BmiScale? bmiScale,
    String? bodyGoal,
    Set<String>? enabledMeasurementGroups,
  }) {
    return AppSettings(
      weightUnit: weightUnit ?? this.weightUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      soundAndVibration: soundAndVibration ?? this.soundAndVibration,
      autoStartWorkout: autoStartWorkout ?? this.autoStartWorkout,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
      heightUnit: heightUnit ?? this.heightUnit,
      bmiScale: bmiScale ?? this.bmiScale,
      bodyGoal: bodyGoal ?? this.bodyGoal,
      enabledMeasurementGroups:
          enabledMeasurementGroups ?? this.enabledMeasurementGroups,
    );
  }

  @override
  List<Object?> get props => [
    weightUnit,
    distanceUnit,
    defaultRestSeconds,
    soundAndVibration,
    autoStartWorkout,
    keepScreenOn,
    firstDayOfWeek,
    heightUnit,
    bmiScale,
    bodyGoal,
    enabledMeasurementGroups,
  ];
}
