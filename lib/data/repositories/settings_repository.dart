import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String keyWeightUnit = 'settings_weight_unit';
  static const String keyDistanceUnit = 'settings_distance_unit';
  static const String keyDefaultRestSeconds = 'settings_default_rest_seconds';
  static const String keySoundAndVibration = 'settings_sound_vibration';
  static const String keyAutoStartWorkout = 'settings_auto_start_workout';
  static const String keyKeepScreenOn = 'settings_keep_screen_on';
  static const String keyFirstDayOfWeek = 'settings_first_day_of_week';
  static const String keyHeightUnit = 'settings_height_unit';
  static const String keyBmiScale = 'settings_bmi_scale';
  static const String keyBodyGoal = 'settings_body_goal';
  static const String keyMeasurementGroups = 'settings_measurement_groups';
  static const String keyOnboardingSeen = 'onboarding_seen';

  AppSettings load() {
    final weightRaw = _prefs.getString(keyWeightUnit);
    final distanceRaw = _prefs.getString(keyDistanceUnit);
    final heightRaw = _prefs.getString(keyHeightUnit);
    final bmiRaw = _prefs.getString(keyBmiScale);
    final groupsRaw = _prefs.getStringList(keyMeasurementGroups);

    return AppSettings(
      weightUnit: weightRaw == 'lb' ? WeightUnit.lb : WeightUnit.kg,
      distanceUnit: distanceRaw == 'mi' ? DistanceUnit.mi : DistanceUnit.km,
      defaultRestSeconds: _prefs.getInt(keyDefaultRestSeconds) ?? 90,
      soundAndVibration: _prefs.getBool(keySoundAndVibration) ?? true,
      autoStartWorkout: _prefs.getBool(keyAutoStartWorkout) ?? true,
      keepScreenOn: _prefs.getBool(keyKeepScreenOn) ?? true,
      firstDayOfWeek: _prefs.getInt(keyFirstDayOfWeek) ?? 1,
      heightUnit: heightRaw == 'in' ? HeightUnit.inches : HeightUnit.cm,
      bmiScale: bmiRaw == 'asian' ? BmiScale.asian : BmiScale.who,
      bodyGoal: _prefs.getString(keyBodyGoal) ?? 'Lose fat',
      enabledMeasurementGroups: groupsRaw != null
          ? groupsRaw.toSet()
          : MeasurementGroups.defaultIds,
    );
  }

  Future<void> setWeightUnit(WeightUnit unit) =>
      _prefs.setString(keyWeightUnit, unit.name);

  Future<void> setDistanceUnit(DistanceUnit unit) =>
      _prefs.setString(keyDistanceUnit, unit.name);

  Future<void> setDefaultRestSeconds(int seconds) =>
      _prefs.setInt(keyDefaultRestSeconds, seconds);

  Future<void> setSoundAndVibration(bool value) =>
      _prefs.setBool(keySoundAndVibration, value);

  Future<void> setAutoStartWorkout(bool value) =>
      _prefs.setBool(keyAutoStartWorkout, value);

  Future<void> setKeepScreenOn(bool value) =>
      _prefs.setBool(keyKeepScreenOn, value);

  Future<void> setFirstDayOfWeek(int weekday) =>
      _prefs.setInt(keyFirstDayOfWeek, weekday);

  Future<void> setHeightUnit(HeightUnit unit) =>
      _prefs.setString(keyHeightUnit, unit == HeightUnit.inches ? 'in' : 'cm');

  Future<void> setBmiScale(BmiScale scale) =>
      _prefs.setString(keyBmiScale, scale.name);

  Future<void> setBodyGoal(String goal) => _prefs.setString(keyBodyGoal, goal);

  Future<void> setMeasurementGroups(Set<String> groups) =>
      _prefs.setStringList(keyMeasurementGroups, groups.toList());

  Future<void> resetToDefaults() async {
    await _prefs.remove(keyWeightUnit);
    await _prefs.remove(keyDistanceUnit);
    await _prefs.remove(keyDefaultRestSeconds);
    await _prefs.remove(keySoundAndVibration);
    await _prefs.remove(keyAutoStartWorkout);
    await _prefs.remove(keyKeepScreenOn);
    await _prefs.remove(keyFirstDayOfWeek);
    await _prefs.remove(keyHeightUnit);
    await _prefs.remove(keyBmiScale);
    await _prefs.remove(keyBodyGoal);
    await _prefs.remove(keyMeasurementGroups);
    await _prefs.setBool(keyOnboardingSeen, false);
  }

  /// Non-secret preferences exported in CSV backups.
  Map<String, String> exportablePreferences() {
    final result = <String, String>{};
    for (final key in _prefs.getKeys()) {
      if (key.contains('token') ||
          key.contains('secret') ||
          key.contains('email') ||
          key.contains('auth')) {
        continue;
      }
      final val = _prefs.get(key);
      if (val != null) {
        result[key] = val.toString();
      }
    }
    return result;
  }

  Future<void> restorePreferences(Map<String, String> entries) async {
    for (final entry in entries.entries) {
      final k = entry.key;
      final v = entry.value;
      if (k == keyDefaultRestSeconds || k == keyFirstDayOfWeek) {
        final parsed = int.tryParse(v);
        if (parsed != null) await _prefs.setInt(k, parsed);
      } else if (k == keySoundAndVibration ||
          k == keyAutoStartWorkout ||
          k == keyKeepScreenOn ||
          k == keyOnboardingSeen) {
        await _prefs.setBool(k, v == 'true');
      } else if (k == keyMeasurementGroups) {
        final cleaned = v
            .replaceAll('[', '')
            .replaceAll(']', '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        await _prefs.setStringList(k, cleaned);
      } else {
        await _prefs.setString(k, v);
      }
    }
  }
}
