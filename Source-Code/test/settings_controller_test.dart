import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:translia/providers/settings_controller.dart';
import 'package:translia/services/preferences_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AppSettingsController', () {
    test('loads sensible defaults and persists all user settings', () async {
      final controller = AppSettingsController();
      await controller.initialize();

      expect(controller.themeMode, ThemeMode.system);
      expect(controller.appLanguage, AppLanguage.bilingual);
      expect(controller.dailyReminders, isTrue);
      expect(controller.reminderTime, '08:30');
      expect(controller.quizAlerts, isTrue);
      expect(controller.streakAlerts, isTrue);
      expect(controller.soundEffects, isTrue);
      expect(controller.autoPronounce, isFalse);
      expect(controller.speechRate, closeTo(0.45, 0.001));

      await controller.setThemeMode(ThemeMode.dark);
      await controller.setAppLanguage(AppLanguage.tamil);
      await controller.setDailyReminders(false);
      await controller.setReminderTime('19:15');
      await controller.setQuizAlerts(false);
      await controller.setStreakAlerts(false);
      await controller.setSoundEffects(false);
      await controller.setAutoPronounce(true);
      await controller.setSpeechRate(0.75);

      // Restore in a fresh controller instance
      final reloaded = AppSettingsController();
      await reloaded.initialize();

      expect(reloaded.themeMode, ThemeMode.dark);
      expect(reloaded.appLanguage, AppLanguage.tamil);
      expect(reloaded.dailyReminders, isFalse);
      expect(reloaded.reminderTime, '19:15');
      expect(reloaded.quizAlerts, isFalse);
      expect(reloaded.streakAlerts, isFalse);
      expect(reloaded.soundEffects, isFalse);
      expect(reloaded.autoPronounce, isTrue);
      expect(reloaded.speechRate, closeTo(0.75, 0.001));

      controller.dispose();
      reloaded.dispose();
    });

    test('clamps speech rate safely to supported range', () async {
      final controller = AppSettingsController();
      await controller.initialize();

      await controller.setSpeechRate(2.0);
      expect(controller.speechRate, closeTo(0.85, 0.001));

      await controller.setSpeechRate(0.05);
      expect(controller.speechRate, closeTo(0.25, 0.001));

      controller.dispose();
    });
  });
}
