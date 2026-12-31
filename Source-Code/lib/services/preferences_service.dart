import 'package:shared_preferences/shared_preferences.dart';

/// Local persistence helper for lightweight app preferences.
class PreferencesService {
  const PreferencesService();

  static const String _onboardingCompleteKey = 'has_completed_onboarding';

  Future<bool> hasCompletedOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_onboardingCompleteKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingCompleteKey, completed);
    } catch (_) {
      // Fail gracefully if local storage is unavailable in constrained contexts.
    }
  }
}
