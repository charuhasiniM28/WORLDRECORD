import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:translia/app.dart';
import 'package:translia/models/dictionary_entry.dart';
import 'package:translia/models/quiz_result.dart';
import 'package:translia/models/vocabulary_category.dart';
import 'package:translia/providers/learning_controller.dart';
import 'package:translia/providers/settings_controller.dart';
import 'package:translia/screens/achievements_screen.dart';
import 'package:translia/screens/category_words_screen.dart';
import 'package:translia/screens/daily_challenge_screen.dart';
import 'package:translia/screens/english_to_tamil_search_screen.dart';
import 'package:translia/screens/learning_history_screen.dart';
import 'package:translia/screens/level_words_screen.dart';
import 'package:translia/screens/progress_dashboard_screen.dart';
import 'package:translia/screens/quiz_result_screen.dart';
import 'package:translia/screens/settings_screen.dart';
import 'package:translia/screens/tamil_to_english_search_screen.dart';
import 'package:translia/screens/word_detail_screen.dart';
import 'package:translia/services/pronunciation_service.dart';

class _NoopEngine implements PronunciationEngine {
  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required void Function(String message) onError,
  }) async {}

  @override
  Future<void> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
  }) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
      'All core tabs and Practice modes render without overflow on 360x780 phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Verify all 5 bottom navigation tabs on narrow phone width
    for (final tab in ['Dictionary', 'Practice', 'Saved', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Tab $tab overflowed');
    }

    // Exercise all 5 Practice modes on narrow phone width
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Practice'),
      ),
    );
    await tester.pumpAndSettle();
    for (final mode in ['Quick Quiz', 'Fill Blanks', 'Match', 'Translate']) {
      await tester.ensureVisible(find.text(mode));
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Practice mode $mode overflowed',
      );
    }
  });

  testWidgets(
      'All secondary screens render without overflow on 360x780 phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final learning = LearningController();
    await learning.initialize();
    await learning.recordSearch('Serenity');
    await learning.toggleLearned('wisdom');
    await learning.recordQuizScore(
      englishToTamil: false,
      score: 4,
      totalQuestions: 5,
    );
    final settings = AppSettingsController();
    await settings.initialize();
    final pronunciation = PronunciationController(engine: _NoopEngine());
    final samples = DictionaryEntry.samples;

    final screens = <(String, Widget)>[
      (
        'EnglishToTamilSearchScreen',
        EnglishToTamilSearchScreen(
          controller: learning,
          initialQuery: 'Serenity',
        ),
      ),
      (
        'TamilToEnglishSearchScreen',
        TamilToEnglishSearchScreen(
          controller: learning,
          initialQuery: 'அமைதி',
        ),
      ),
      (
        'WordDetailScreen',
        WordDetailScreen(
          controller: learning,
          entry: samples.first,
          pronunciationController: pronunciation,
        ),
      ),
      (
        'CategoryWordsScreen',
        CategoryWordsScreen(
          controller: learning,
          category: VocabularyCategory.all.first,
        ),
      ),
      (
        'LevelWordsScreen',
        LevelWordsScreen(
          controller: learning,
          level: VocabularyLevel.advanced,
        ),
      ),
      (
        'DailyChallengeScreen',
        DailyChallengeScreen(
          controller: learning,
          pronunciationController: pronunciation,
        ),
      ),
      (
        'ProgressDashboardScreen',
        ProgressDashboardScreen(controller: learning),
      ),
      (
        'LearningHistoryScreen',
        LearningHistoryScreen(controller: learning),
      ),
      (
        'AchievementsScreen',
        AchievementsScreen(controller: learning),
      ),
      (
        'QuizResultScreen',
        QuizResultScreen(
          result: QuizResult(
            quizTitle: 'தமிழ் → EN Quiz',
            isEnglishToTamil: false,
            bestStreak: 2,
            answers: <QuizAnswerRecord>[
              QuizAnswerRecord(
                entry: samples[0],
                selectedOption: samples[0],
                isCorrect: true,
              ),
              QuizAnswerRecord(
                entry: samples[1],
                selectedOption: samples[2],
                isCorrect: false,
              ),
            ],
          ),
        ),
      ),
      (
        'SettingsScreen',
        SettingsScreen(
          settingsController: settings,
          learningController: learning,
        ),
      ),
    ];

    for (final (name, screen) in screens) {
      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$name overflowed');
    }

    pronunciation.dispose();
    settings.dispose();
    learning.dispose();
  });
}
