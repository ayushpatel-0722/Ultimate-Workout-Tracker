import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';

void main() {
  test('SettingsRepository & SettingsCubit persist and reload defaults and updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);
    final cubit = SettingsCubit(repo);

    expect(cubit.state, const AppSettings());
    expect(cubit.state.defaultRestSeconds, 90);
    expect(cubit.state.weightUnit, WeightUnit.kg);

    await cubit.setWeightUnit(WeightUnit.lb);
    await cubit.setDistanceUnit(DistanceUnit.mi);
    await cubit.setDefaultRestSeconds(120);
    await cubit.setFirstDayOfWeek(7);
    await cubit.setBmiScale(BmiScale.asian);
    await cubit.setBodyGoal('Build muscle');

    final reloaded = SettingsCubit(repo);
    expect(reloaded.state.weightUnit, WeightUnit.lb);
    expect(reloaded.state.distanceUnit, DistanceUnit.mi);
    expect(reloaded.state.defaultRestSeconds, 120);
    expect(reloaded.state.firstDayOfWeek, 7);
    expect(reloaded.state.bmiScale, BmiScale.asian);
    expect(reloaded.state.bodyGoal, 'Build muscle');
  });

  test('ThemeCubit switches between Dark Gym and Hariyali themes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(prefs);

    expect(themeCubit.state, AppThemeType.darkGym);
    await themeCubit.setTheme(AppThemeType.hariyali);
    expect(themeCubit.state, AppThemeType.hariyali);
    expect(prefs.getString('app_theme'), 'hariyali');
  });
}
