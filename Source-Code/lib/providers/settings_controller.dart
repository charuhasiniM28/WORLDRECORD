import 'package:material_ui/material_ui.dart';

import '../services/preferences_service.dart';
import '../services/pronunciation_service.dart';

/// Manages persisted user preferences for theme mode, interface language,
/// notifications, and sound/pronunciation controls.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController({
    PreferencesService preferencesService = const PreferencesService(),
    ThemeMode initialThemeMode = ThemeMode.system,
  })  : _preferences = preferencesService,
        _themeMode = initialThemeMode;

  final PreferencesService _preferences;

  ThemeMode _themeMode;
  AppLanguage _appLanguage = AppLanguage.bilingual;
  bool _dailyReminders = true;
  String _reminderTime = '08:30';
  bool _quizAlerts = true;
  bool _streakAlerts = true;
  bool _soundEffects = true;
  bool _autoPronounce = false;
  double _speechRate = 0.45;
  bool _isInitialized = false;
  bool _hasExplicitThemeOverride = false;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get appLanguage => _appLanguage;
  bool get dailyReminders => _dailyReminders;
  String get reminderTime => _reminderTime;
  bool get quizAlerts => _quizAlerts;
  bool get streakAlerts => _streakAlerts;
  bool get soundEffects => _soundEffects;
  bool get autoPronounce => _autoPronounce;
  double get speechRate => _speechRate;
  bool get isInitialized => _isInitialized;

  ThemeMode _parseThemeMode(String name) => switch (name) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> initialize({bool respectInitialTheme = false}) async {
    try {
      final data = await _preferences.loadSettings();
      if (!respectInitialTheme && !_hasExplicitThemeOverride) {
        _themeMode = _parseThemeMode(data.themeModeName);
      }
      _appLanguage = data.appLanguage;
      _dailyReminders = data.dailyReminders;
      _reminderTime = data.reminderTime;
      _quizAlerts = data.quizAlerts;
      _streakAlerts = data.streakAlerts;
      _soundEffects = data.soundEffects;
      _autoPronounce = data.autoPronounce;
      _speechRate = data.speechRate;
      PronunciationController.defaultSpeechRate = _speechRate;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasExplicitThemeOverride = true;
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferences.saveThemeMode(mode.name);
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    if (_appLanguage == language) return;
    _appLanguage = language;
    notifyListeners();
    await _preferences.saveAppLanguage(language);
  }

  Future<void> setDailyReminders(bool enabled) async {
    if (_dailyReminders == enabled) return;
    _dailyReminders = enabled;
    notifyListeners();
    await _preferences.saveDailyReminders(enabled);
  }

  Future<void> setReminderTime(String time) async {
    final trimmed = time.trim();
    if (trimmed.isEmpty || _reminderTime == trimmed) return;
    _reminderTime = trimmed;
    notifyListeners();
    await _preferences.saveReminderTime(trimmed);
  }

  Future<void> setQuizAlerts(bool enabled) async {
    if (_quizAlerts == enabled) return;
    _quizAlerts = enabled;
    notifyListeners();
    await _preferences.saveQuizAlerts(enabled);
  }

  Future<void> setStreakAlerts(bool enabled) async {
    if (_streakAlerts == enabled) return;
    _streakAlerts = enabled;
    notifyListeners();
    await _preferences.saveStreakAlerts(enabled);
  }

  Future<void> setSoundEffects(bool enabled) async {
    if (_soundEffects == enabled) return;
    _soundEffects = enabled;
    notifyListeners();
    await _preferences.saveSoundEffects(enabled);
  }

  Future<void> setAutoPronounce(bool enabled) async {
    if (_autoPronounce == enabled) return;
    _autoPronounce = enabled;
    notifyListeners();
    await _preferences.saveAutoPronounce(enabled);
  }

  Future<void> setSpeechRate(double rate) async {
    final clamped = rate.clamp(0.25, 0.85);
    if ((_speechRate - clamped).abs() < 0.001) return;
    _speechRate = clamped;
    PronunciationController.defaultSpeechRate = clamped;
    notifyListeners();
    await _preferences.saveSpeechRate(clamped);
  }
}
