import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';

/// Persists and switches the active [AppThemeType].
class ThemeCubit extends Cubit<AppThemeType> {
  ThemeCubit(this._prefs) : super(_loadInitial(_prefs));

  static const String _themeKey = 'app_theme';

  final SharedPreferences _prefs;

  static AppThemeType _loadInitial(SharedPreferences prefs) {
    final stored = prefs.getString(_themeKey);
    return switch (stored) {
      'hariyali' => AppThemeType.hariyali,
      _ => AppThemeType.darkGym,
    };
  }

  Future<void> setTheme(AppThemeType type) async {
    if (state == type) return;
    await _prefs.setString(_themeKey, type.name);
    emit(type);
  }

  Future<void> toggleTheme() {
    final next = state == AppThemeType.darkGym
        ? AppThemeType.hariyali
        : AppThemeType.darkGym;
    return setTheme(next);
  }
}
