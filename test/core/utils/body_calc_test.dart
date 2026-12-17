import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';

void main() {
  test('BMI and WHO/Asian labels', () {
    final bmi = BodyCalc.bmi(weightKg: 75.0, heightCm: 175.0)!;
    expect(bmi, closeTo(24.49, 0.02));
    expect(BodyCalc.bmiCategory(bmi, BmiScale.who), BmiCategory.normal);
    expect(BodyCalc.bmiCategory(bmi, BmiScale.asian), BmiCategory.over);

    expect(BodyCalc.bmiCategory(18.0, BmiScale.who), BmiCategory.under);
    expect(BodyCalc.bmiCategory(27.5, BmiScale.asian), BmiCategory.obese);
    expect(BodyCalc.bmiCategory(30.0, BmiScale.who), BmiCategory.obese);
  });

  test('Fat mass <-> fat %, lean mass, WHR, WHtR', () {
    final fm = BodyCalc.fatMassFromPct(weightKg: 80, bodyFatPct: 20);
    expect(fm, closeTo(16.0, 0.001));
    expect(
      BodyCalc.fatPctFromMass(weightKg: 80, fatMassKg: 16),
      closeTo(20.0, 0.001),
    );
    expect(
      BodyCalc.leanMass(weightKg: 80, fatMassKg: 16),
      closeTo(64.0, 0.001),
    );

    expect(BodyCalc.whr(waistCm: 90, hipsCm: 100), closeTo(0.9, 0.001));
    expect(BodyCalc.whtr(waistCm: 88, heightCm: 176), closeTo(0.5, 0.001));
  });

  test('lrDiffPct thresholds and balance categories', () {
    final diffBalanced = BodyCalc.lrDiffPct(right: 10.2, left: 10.0)!;
    expect(diffBalanced, closeTo(1.96, 0.05));
    expect(BodyCalc.balanceCategory(diffBalanced), BalanceCategory.balanced);

    final diffSlight = BodyCalc.lrDiffPct(right: 10.5, left: 10.0)!;
    expect(BodyCalc.balanceCategory(diffSlight), BalanceCategory.slight);

    final diffNoticeable = BodyCalc.lrDiffPct(right: 11.0, left: 10.0)!;
    expect(
      BodyCalc.balanceCategory(diffNoticeable),
      BalanceCategory.noticeable,
    );
  });

  test('change, pctChange skipped for %, ratePerWeek, and changeTone', () {
    expect(BodyCalc.change(80, 75), -5);
    expect(BodyCalc.pctChange(80, 76), closeTo(-5.0, 0.001));
    expect(BodyCalc.pctChange(22, 20, isPercentage: true), isNull);
    expect(BodyCalc.ratePerWeek(-2.0, 14), closeTo(-1.0, 0.001));

    // Body fat down = positive; muscle up = positive
    expect(
      BodyCalc.changeTone(BodyMetric.bodyFatPct, -1.0, 'Lose fat'),
      ChangeTone.positive,
    );
    expect(
      BodyCalc.changeTone(BodyMetric.skeletalMuscle, 0.5, 'Lose fat'),
      ChangeTone.positive,
    );

    // Weight follows body goal
    expect(
      BodyCalc.changeTone(BodyMetric.weight, -1.0, 'Lose fat'),
      ChangeTone.positive,
    );
    expect(
      BodyCalc.changeTone(BodyMetric.weight, 1.0, 'Build muscle'),
      ChangeTone.positive,
    );
    expect(
      BodyCalc.changeTone(BodyMetric.weight, 1.0, 'Maintain'),
      ChangeTone.neutral,
    );
    expect(
      BodyCalc.changeTone(BodyMetric.chest, 2.0, 'Lose fat'),
      ChangeTone.neutral,
    );
  });
}
