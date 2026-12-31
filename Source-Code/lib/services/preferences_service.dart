import 'package:shared_preferences/shared_preferences.dart';

/// Interface language preference for Translia.
enum AppLanguage {
  bilingual,
  english,
  tamil,
}

extension AppLanguageX on AppLanguage {
  String get label => switch (this) {
        AppLanguage.bilingual => 'Bilingual',
        AppLanguage.english => 'English',
        AppLanguage.tamil => 'தமிழ்',
      };
}

/// Persisted snapshot of Translia's appearance, language, notification, and
/// audio settings.
class AppSettingsData {
  const AppSettingsData({
    this.themeModeName = 'system',
    this.appLanguage = AppLanguage.bilingual,
    this.dailyReminders = true,
    this.reminderTime = '08:30',
    this.quizAlerts = true,
    this.streakAlerts = true,
    this.soundEffects = true,
    this.autoPronounce = false,
    this.speechRate = 0.45,
  });

  final String themeModeName;
  final AppLanguage appLanguage;
  final bool dailyReminders;
  final String reminderTime;
  final bool quizAlerts;
  final bool streakAlerts;
  final bool soundEffects;
  final bool autoPronounce;
  final double speechRate;
}

/// Local persistence helper for onboarding and user app preferences backed by
/// [SharedPreferences].
class PreferencesService {
  const PreferencesService();

  static const String _onboardingCompleteKey = 'has_completed_onboarding';
  static const String _themeModeKey = 'translia_theme_mode';
  static const String _appLanguageKey = 'translia_app_language';
  static const String _dailyRemindersKey = 'translia_daily_reminders';
  static const String _reminderTimeKey = 'translia_reminder_time';
  static const String _quizAlertsKey = 'translia_quiz_alerts';
  static const String _streakAlertsKey = 'translia_streak_alerts';
  static const String _soundEffectsKey = 'translia_sound_effects';
  static const String _autoPronounceKey = 'translia_auto_pronounce';
  static const String _speechRateKey = 'translia_speech_rate';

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

  Future<AppSettingsData> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawLang = prefs.getString(_appLanguageKey);
      final appLanguage = AppLanguage.values.firstWhere(
        (lang) => lang.name == rawLang,
        orElse: () => AppLanguage.bilingual,
      );
      return AppSettingsData(
        themeModeName: prefs.getString(_themeModeKey) ?? 'system',
        appLanguage: appLanguage,
        dailyReminders: prefs.getBool(_dailyRemindersKey) ?? true,
        reminderTime: prefs.getString(_reminderTimeKey) ?? '08:30',
        quizAlerts: prefs.getBool(_quizAlertsKey) ?? true,
        streakAlerts: prefs.getBool(_streakAlertsKey) ?? true,
        soundEffects: prefs.getBool(_soundEffectsKey) ?? true,
        autoPronounce: prefs.getBool(_autoPronounceKey) ?? false,
        speechRate: (prefs.getDouble(_speechRateKey) ?? 0.45).clamp(0.25, 0.85),
      );
    } catch (_) {
      return const AppSettingsData();
    }
  }

  Future<void> saveThemeMode(String modeName) =>
      _setString(_themeModeKey, modeName);

  Future<void> saveAppLanguage(AppLanguage language) =>
      _setString(_appLanguageKey, language.name);

  Future<void> saveDailyReminders(bool enabled) =>
      _setBool(_dailyRemindersKey, enabled);

  Future<void> saveReminderTime(String time) =>
      _setString(_reminderTimeKey, time);

  Future<void> saveQuizAlerts(bool enabled) =>
      _setBool(_quizAlertsKey, enabled);

  Future<void> saveStreakAlerts(bool enabled) =>
      _setBool(_streakAlertsKey, enabled);

  Future<void> saveSoundEffects(bool enabled) =>
      _setBool(_soundEffectsKey, enabled);

  Future<void> saveAutoPronounce(bool enabled) =>
      _setBool(_autoPronounceKey, enabled);

  Future<void> saveSpeechRate(double rate) =>
      _setDouble(_speechRateKey, rate.clamp(0.25, 0.85));

  Future<void> _setString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> _setBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _setDouble(String key, double value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(key, value);
    } catch (_) {}
  }
}
