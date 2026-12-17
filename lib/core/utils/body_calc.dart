import 'package:ultimateworkouttracker/data/models/app_settings.dart';

enum BmiCategory {
  under('Under'),
  normal('Normal'),
  over('Over'),
  obese('Obese');

  const BmiCategory(this.label);
  final String label;
}

enum BalanceCategory {
  balanced('Balanced'),
  slight('Slight'),
  noticeable('Noticeable');

  const BalanceCategory(this.label);
  final String label;
}

enum ChangeTone { positive, negative, neutral }

enum BodyMetric {
  weight('Weight', 'kg', isPercentage: false),
  height('Height', 'cm', isPercentage: false),
  bmi('BMI', '', isPercentage: false),
  bodyFatPct('Body fat', '%', isPercentage: true),
  fatMass('Fat mass', 'kg', isPercentage: false),
  skeletalMuscle('Skeletal muscle', 'kg', isPercentage: false),
  visceralFat('Visceral fat', '', isPercentage: false),
  bodyWaterPct('Body water', '%', isPercentage: true),
  boneMass('Bone mass', 'kg', isPercentage: false),
  bmr('BMR', 'kcal', isPercentage: false),
  fatRightArm('Right arm fat', 'kg', isPercentage: false),
  fatLeftArm('Left arm fat', 'kg', isPercentage: false),
  fatTrunk('Trunk fat', 'kg', isPercentage: false),
  fatRightLeg('Right leg fat', 'kg', isPercentage: false),
  fatLeftLeg('Left leg fat', 'kg', isPercentage: false),
  muscleRightArm('Right arm muscle', 'kg', isPercentage: false),
  muscleLeftArm('Left arm muscle', 'kg', isPercentage: false),
  muscleTrunk('Trunk muscle', 'kg', isPercentage: false),
  muscleRightLeg('Right leg muscle', 'kg', isPercentage: false),
  muscleLeftLeg('Left leg muscle', 'kg', isPercentage: false),
  neck('Neck', 'cm', isPercentage: false),
  chest('Chest', 'cm', isPercentage: false),
  shoulders('Shoulders', 'cm', isPercentage: false),
  waist('Waist', 'cm', isPercentage: false),
  hips('Hips', 'cm', isPercentage: false),
  rightArm('Right arm', 'cm', isPercentage: false),
  leftArm('Left arm', 'cm', isPercentage: false),
  forearmRight('Right forearm', 'cm', isPercentage: false),
  forearmLeft('Left forearm', 'cm', isPercentage: false),
  thighRight('Right thigh', 'cm', isPercentage: false),
  thighLeft('Left thigh', 'cm', isPercentage: false),
  calfRight('Right calf', 'cm', isPercentage: false),
  calfLeft('Left calf', 'cm', isPercentage: false),
  restingHr('Resting HR', 'bpm', isPercentage: false),
  whr('Waist-to-hip', '', isPercentage: false),
  whtr('Waist-to-height', '', isPercentage: false);

  const BodyMetric(this.label, this.baseUnit, {required this.isPercentage});

  final String label;
  final String baseUnit;
  final bool isPercentage;
}

/// Pure body-composition and comparison calculation helpers.
abstract final class BodyCalc {
  static double? bmi({required double weightKg, required double? heightCm}) {
    if (weightKg <= 0 || heightCm == null || heightCm <= 0) return null;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  static BmiCategory bmiCategory(double bmiValue, BmiScale scale) {
    switch (scale) {
      case BmiScale.who:
        if (bmiValue < 18.5) return BmiCategory.under;
        if (bmiValue < 25.0) return BmiCategory.normal;
        if (bmiValue < 30.0) return BmiCategory.over;
        return BmiCategory.obese;
      case BmiScale.asian:
        if (bmiValue < 18.5) return BmiCategory.under;
        if (bmiValue < 23.0) return BmiCategory.normal;
        if (bmiValue < 27.5) return BmiCategory.over;
        return BmiCategory.obese;
    }
  }

  static double fatMassFromPct({
    required double weightKg,
    required double bodyFatPct,
  }) => weightKg * bodyFatPct / 100.0;

  static double? fatPctFromMass({
    required double weightKg,
    required double fatMassKg,
  }) {
    if (weightKg <= 0) return null;
    return fatMassKg / weightKg * 100.0;
  }

  static double leanMass({
    required double weightKg,
    required double fatMassKg,
  }) => weightKg - fatMassKg;

  static double? lrDiffPct({required double? right, required double? left}) {
    if (right == null || left == null) return null;
    final maxVal = right > left ? right : left;
    if (maxVal <= 0) return 0;
    return (right - left).abs() / maxVal * 100.0;
  }

  static BalanceCategory balanceCategory(double diffPct) {
    if (diffPct < 3.0) return BalanceCategory.balanced;
    if (diffPct <= 6.0) return BalanceCategory.slight;
    return BalanceCategory.noticeable;
  }

  static double? whr({required double? waistCm, required double? hipsCm}) {
    if (waistCm == null || hipsCm == null || hipsCm <= 0) return null;
    return waistCm / hipsCm;
  }

  static double? whtr({required double? waistCm, required double? heightCm}) {
    if (waistCm == null || heightCm == null || heightCm <= 0) return null;
    return waistCm / heightCm;
  }

  static double change(double a, double b) => b - a;

  /// Percentage change for non-% metrics; returns null when `a == 0` or `isPercentage`.
  static double? pctChange(double a, double b, {bool isPercentage = false}) {
    if (isPercentage || a == 0) return null;
    return (b - a) / a * 100.0;
  }

  static double? ratePerWeek(double delta, int days) {
    if (days <= 0) return null;
    return delta / (days / 7.0);
  }

  static ChangeTone changeTone(
    BodyMetric metric,
    double delta,
    String bodyGoal,
  ) {
    if (delta == 0) return ChangeTone.neutral;

    switch (metric) {
      case BodyMetric.bodyFatPct:
      case BodyMetric.fatMass:
      case BodyMetric.visceralFat:
      case BodyMetric.fatRightArm:
      case BodyMetric.fatLeftArm:
      case BodyMetric.fatTrunk:
      case BodyMetric.fatRightLeg:
      case BodyMetric.fatLeftLeg:
      case BodyMetric.waist:
      case BodyMetric.whr:
      case BodyMetric.whtr:
        return delta < 0 ? ChangeTone.positive : ChangeTone.negative;

      case BodyMetric.skeletalMuscle:
      case BodyMetric.muscleRightArm:
      case BodyMetric.muscleLeftArm:
      case BodyMetric.muscleTrunk:
      case BodyMetric.muscleRightLeg:
      case BodyMetric.muscleLeftLeg:
        return delta > 0 ? ChangeTone.positive : ChangeTone.negative;

      case BodyMetric.weight:
        final goal = bodyGoal.toLowerCase();
        if (goal.contains('lose')) {
          return delta < 0 ? ChangeTone.positive : ChangeTone.negative;
        }
        if (goal.contains('build')) {
          return delta > 0 ? ChangeTone.positive : ChangeTone.negative;
        }
        return ChangeTone.neutral;

      default:
        return ChangeTone.neutral;
    }
  }
}
