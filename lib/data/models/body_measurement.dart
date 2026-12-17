import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';

enum MeasurementSource {
  manual('manual', 'Manual'),
  smartScale('smart_scale', 'Smart scale'),
  inbody('inbody', 'InBody'),
  dexa('dexa', 'DEXA'),
  tape('tape', 'Tape');

  const MeasurementSource(this.id, this.label);
  final String id;
  final String label;

  static MeasurementSource fromId(String? id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return MeasurementSource.manual;
  }
}

/// Body measurement entry persisted in `body_measurements`.
/// Empty optional fields are always stored as `null` (never `0`).
class BodyMeasurement extends Equatable {
  const BodyMeasurement({
    required this.id,
    required this.date,
    this.heightCm,
    required this.weightKg,
    this.bodyFatPct,
    this.fatMassKg,
    this.skeletalMuscleKg,
    this.visceralFatLevel,
    this.bodyWaterPct,
    this.boneMassKg,
    this.bmrKcal,
    this.fatRightArmKg,
    this.fatLeftArmKg,
    this.fatTrunkKg,
    this.fatRightLegKg,
    this.fatLeftLegKg,
    this.muscleRightArmKg,
    this.muscleLeftArmKg,
    this.muscleTrunkKg,
    this.muscleRightLegKg,
    this.muscleLeftLegKg,
    this.neckCm,
    this.chestCm,
    this.shouldersCm,
    this.waistCm,
    this.hipsCm,
    this.rightArmCm,
    this.leftArmCm,
    this.forearmRightCm,
    this.forearmLeftCm,
    this.thighRightCm,
    this.thighLeftCm,
    this.calfRightCm,
    this.calfLeftCm,
    this.restingHrBpm,
    this.source = MeasurementSource.manual,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String date; // YYYY-MM-DD
  final double? heightCm;
  final double weightKg;
  final double? bodyFatPct;
  final double? fatMassKg;
  final double? skeletalMuscleKg;
  final int? visceralFatLevel;
  final double? bodyWaterPct;
  final double? boneMassKg;
  final int? bmrKcal;
  final double? fatRightArmKg;
  final double? fatLeftArmKg;
  final double? fatTrunkKg;
  final double? fatRightLegKg;
  final double? fatLeftLegKg;
  final double? muscleRightArmKg;
  final double? muscleLeftArmKg;
  final double? muscleTrunkKg;
  final double? muscleRightLegKg;
  final double? muscleLeftLegKg;
  final double? neckCm;
  final double? chestCm;
  final double? shouldersCm;
  final double? waistCm;
  final double? hipsCm;
  final double? rightArmCm;
  final double? leftArmCm;
  final double? forearmRightCm;
  final double? forearmLeftCm;
  final double? thighRightCm;
  final double? thighLeftCm;
  final double? calfRightCm;
  final double? calfLeftCm;
  final int? restingHrBpm;
  final MeasurementSource source;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime get parsedDate => DateTime.parse(date);

  double? get effectiveFatMassKg =>
      fatMassKg ??
      (bodyFatPct != null
          ? BodyCalc.fatMassFromPct(weightKg: weightKg, bodyFatPct: bodyFatPct!)
          : null);

  double? get effectiveBodyFatPct =>
      bodyFatPct ??
      (fatMassKg != null
          ? BodyCalc.fatPctFromMass(weightKg: weightKg, fatMassKg: fatMassKg!)
          : null);

  double? valueForMetric(BodyMetric metric, {double? fallbackHeightCm}) {
    final h = heightCm ?? fallbackHeightCm;
    return switch (metric) {
      BodyMetric.weight => weightKg,
      BodyMetric.height => heightCm,
      BodyMetric.bmi => BodyCalc.bmi(weightKg: weightKg, heightCm: h),
      BodyMetric.bodyFatPct => effectiveBodyFatPct,
      BodyMetric.fatMass => effectiveFatMassKg,
      BodyMetric.skeletalMuscle => skeletalMuscleKg,
      BodyMetric.visceralFat => visceralFatLevel?.toDouble(),
      BodyMetric.bodyWaterPct => bodyWaterPct,
      BodyMetric.boneMass => boneMassKg,
      BodyMetric.bmr => bmrKcal?.toDouble(),
      BodyMetric.fatRightArm => fatRightArmKg,
      BodyMetric.fatLeftArm => fatLeftArmKg,
      BodyMetric.fatTrunk => fatTrunkKg,
      BodyMetric.fatRightLeg => fatRightLegKg,
      BodyMetric.fatLeftLeg => fatLeftLegKg,
      BodyMetric.muscleRightArm => muscleRightArmKg,
      BodyMetric.muscleLeftArm => muscleLeftArmKg,
      BodyMetric.muscleTrunk => muscleTrunkKg,
      BodyMetric.muscleRightLeg => muscleRightLegKg,
      BodyMetric.muscleLeftLeg => muscleLeftLegKg,
      BodyMetric.neck => neckCm,
      BodyMetric.chest => chestCm,
      BodyMetric.shoulders => shouldersCm,
      BodyMetric.waist => waistCm,
      BodyMetric.hips => hipsCm,
      BodyMetric.rightArm => rightArmCm,
      BodyMetric.leftArm => leftArmCm,
      BodyMetric.forearmRight => forearmRightCm,
      BodyMetric.forearmLeft => forearmLeftCm,
      BodyMetric.thighRight => thighRightCm,
      BodyMetric.thighLeft => thighLeftCm,
      BodyMetric.calfRight => calfRightCm,
      BodyMetric.calfLeft => calfLeftCm,
      BodyMetric.restingHr => restingHrBpm?.toDouble(),
      BodyMetric.whr => BodyCalc.whr(waistCm: waistCm, hipsCm: hipsCm),
      BodyMetric.whtr => BodyCalc.whtr(waistCm: waistCm, heightCm: h),
    };
  }

  factory BodyMeasurement.fromMap(Map<String, Object?> map) {
    double? dbl(String k) => (map[k] as num?)?.toDouble();
    int? integer(String k) => (map[k] as num?)?.toInt();

    return BodyMeasurement(
      id: map['id']! as String,
      date: map['date']! as String,
      heightCm: dbl('height_cm'),
      weightKg: (map['weight_kg']! as num).toDouble(),
      bodyFatPct: dbl('body_fat_pct'),
      fatMassKg: dbl('fat_mass_kg'),
      skeletalMuscleKg: dbl('skeletal_muscle_kg'),
      visceralFatLevel: integer('visceral_fat_level'),
      bodyWaterPct: dbl('body_water_pct'),
      boneMassKg: dbl('bone_mass_kg'),
      bmrKcal: integer('bmr_kcal'),
      fatRightArmKg: dbl('fat_right_arm_kg'),
      fatLeftArmKg: dbl('fat_left_arm_kg'),
      fatTrunkKg: dbl('fat_trunk_kg'),
      fatRightLegKg: dbl('fat_right_leg_kg'),
      fatLeftLegKg: dbl('fat_left_leg_kg'),
      muscleRightArmKg: dbl('muscle_right_arm_kg'),
      muscleLeftArmKg: dbl('muscle_left_arm_kg'),
      muscleTrunkKg: dbl('muscle_trunk_kg'),
      muscleRightLegKg: dbl('muscle_right_leg_kg'),
      muscleLeftLegKg: dbl('muscle_left_leg_kg'),
      neckCm: dbl('neck_cm'),
      chestCm: dbl('chest_cm'),
      shouldersCm: dbl('shoulders_cm'),
      waistCm: dbl('waist_cm'),
      hipsCm: dbl('hips_cm'),
      rightArmCm: dbl('right_arm_cm'),
      leftArmCm: dbl('left_arm_cm'),
      forearmRightCm: dbl('forearm_right_cm'),
      forearmLeftCm: dbl('forearm_left_cm'),
      thighRightCm: dbl('thigh_right_cm'),
      thighLeftCm: dbl('thigh_left_cm'),
      calfRightCm: dbl('calf_right_cm'),
      calfLeftCm: dbl('calf_left_cm'),
      restingHrBpm: integer('resting_hr_bpm'),
      source: MeasurementSource.fromId(map['source'] as String?),
      notes: map['notes'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date': date,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'body_fat_pct': bodyFatPct,
      'fat_mass_kg': fatMassKg,
      'skeletal_muscle_kg': skeletalMuscleKg,
      'visceral_fat_level': visceralFatLevel,
      'body_water_pct': bodyWaterPct,
      'bone_mass_kg': boneMassKg,
      'bmr_kcal': bmrKcal,
      'fat_right_arm_kg': fatRightArmKg,
      'fat_left_arm_kg': fatLeftArmKg,
      'fat_trunk_kg': fatTrunkKg,
      'fat_right_leg_kg': fatRightLegKg,
      'fat_left_leg_kg': fatLeftLegKg,
      'muscle_right_arm_kg': muscleRightArmKg,
      'muscle_left_arm_kg': muscleLeftArmKg,
      'muscle_trunk_kg': muscleTrunkKg,
      'muscle_right_leg_kg': muscleRightLegKg,
      'muscle_left_leg_kg': muscleLeftLegKg,
      'neck_cm': neckCm,
      'chest_cm': chestCm,
      'shoulders_cm': shouldersCm,
      'waist_cm': waistCm,
      'hips_cm': hipsCm,
      'right_arm_cm': rightArmCm,
      'left_arm_cm': leftArmCm,
      'forearm_right_cm': forearmRightCm,
      'forearm_left_cm': forearmLeftCm,
      'thigh_right_cm': thighRightCm,
      'thigh_left_cm': thighLeftCm,
      'calf_right_cm': calfRightCm,
      'calf_left_cm': calfLeftCm,
      'resting_hr_bpm': restingHrBpm,
      'source': source.id,
      'notes': notes,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  BodyMeasurement copyWith({
    String? id,
    String? date,
    double? heightCm,
    double? weightKg,
    double? bodyFatPct,
    double? fatMassKg,
    double? skeletalMuscleKg,
    int? visceralFatLevel,
    double? bodyWaterPct,
    double? boneMassKg,
    int? bmrKcal,
    double? fatRightArmKg,
    double? fatLeftArmKg,
    double? fatTrunkKg,
    double? fatRightLegKg,
    double? fatLeftLegKg,
    double? muscleRightArmKg,
    double? muscleLeftArmKg,
    double? muscleTrunkKg,
    double? muscleRightLegKg,
    double? muscleLeftLegKg,
    double? neckCm,
    double? chestCm,
    double? shouldersCm,
    double? waistCm,
    double? hipsCm,
    double? rightArmCm,
    double? leftArmCm,
    double? forearmRightCm,
    double? forearmLeftCm,
    double? thighRightCm,
    double? thighLeftCm,
    double? calfRightCm,
    double? calfLeftCm,
    int? restingHrBpm,
    MeasurementSource? source,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BodyMeasurement(
      id: id ?? this.id,
      date: date ?? this.date,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPct: bodyFatPct ?? this.bodyFatPct,
      fatMassKg: fatMassKg ?? this.fatMassKg,
      skeletalMuscleKg: skeletalMuscleKg ?? this.skeletalMuscleKg,
      visceralFatLevel: visceralFatLevel ?? this.visceralFatLevel,
      bodyWaterPct: bodyWaterPct ?? this.bodyWaterPct,
      boneMassKg: boneMassKg ?? this.boneMassKg,
      bmrKcal: bmrKcal ?? this.bmrKcal,
      fatRightArmKg: fatRightArmKg ?? this.fatRightArmKg,
      fatLeftArmKg: fatLeftArmKg ?? this.fatLeftArmKg,
      fatTrunkKg: fatTrunkKg ?? this.fatTrunkKg,
      fatRightLegKg: fatRightLegKg ?? this.fatRightLegKg,
      fatLeftLegKg: fatLeftLegKg ?? this.fatLeftLegKg,
      muscleRightArmKg: muscleRightArmKg ?? this.muscleRightArmKg,
      muscleLeftArmKg: muscleLeftArmKg ?? this.muscleLeftArmKg,
      muscleTrunkKg: muscleTrunkKg ?? this.muscleTrunkKg,
      muscleRightLegKg: muscleRightLegKg ?? this.muscleRightLegKg,
      muscleLeftLegKg: muscleLeftLegKg ?? this.muscleLeftLegKg,
      neckCm: neckCm ?? this.neckCm,
      chestCm: chestCm ?? this.chestCm,
      shouldersCm: shouldersCm ?? this.shouldersCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      rightArmCm: rightArmCm ?? this.rightArmCm,
      leftArmCm: leftArmCm ?? this.leftArmCm,
      forearmRightCm: forearmRightCm ?? this.forearmRightCm,
      forearmLeftCm: forearmLeftCm ?? this.forearmLeftCm,
      thighRightCm: thighRightCm ?? this.thighRightCm,
      thighLeftCm: thighLeftCm ?? this.thighLeftCm,
      calfRightCm: calfRightCm ?? this.calfRightCm,
      calfLeftCm: calfLeftCm ?? this.calfLeftCm,
      restingHrBpm: restingHrBpm ?? this.restingHrBpm,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    date,
    heightCm,
    weightKg,
    bodyFatPct,
    fatMassKg,
    skeletalMuscleKg,
    visceralFatLevel,
    bodyWaterPct,
    boneMassKg,
    bmrKcal,
    fatRightArmKg,
    fatLeftArmKg,
    fatTrunkKg,
    fatRightLegKg,
    fatLeftLegKg,
    muscleRightArmKg,
    muscleLeftArmKg,
    muscleTrunkKg,
    muscleRightLegKg,
    muscleLeftLegKg,
    neckCm,
    chestCm,
    shouldersCm,
    waistCm,
    hipsCm,
    rightArmCm,
    leftArmCm,
    forearmRightCm,
    forearmLeftCm,
    thighRightCm,
    thighLeftCm,
    calfRightCm,
    calfLeftCm,
    restingHrBpm,
    source,
    notes,
    createdAt,
    updatedAt,
  ];
}
