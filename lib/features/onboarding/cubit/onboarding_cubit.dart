import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages onboarding slide state and persistence of `onboarding_seen`.
class OnboardingCubit extends Cubit<int> {
  OnboardingCubit(this._prefs) : super(0);

  static const String onboardingSeenKey = 'onboarding_seen';
  static const int totalSlides = 4;

  final SharedPreferences _prefs;

  static bool isOnboardingSeen(SharedPreferences prefs) =>
      prefs.getBool(onboardingSeenKey) ?? false;

  void onPageChanged(int index) {
    if (index >= 0 && index < totalSlides && index != state) {
      emit(index);
    }
  }

  Future<void> markOnboardingSeen() async {
    await _prefs.setBool(onboardingSeenKey, true);
  }
}
