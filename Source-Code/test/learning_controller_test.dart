import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:translia/models/achievement.dart';
import 'package:translia/models/daily_challenge.dart';
import 'package:translia/models/dictionary_entry.dart';
import 'package:translia/models/fill_blank_item.dart';
import 'package:translia/models/learning_history_entry.dart';
import 'package:translia/models/quiz_result.dart';
import 'package:translia/models/sentence_translation_item.dart';
import 'package:translia/models/vocabulary_category.dart';
import 'package:translia/providers/learning_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('DictionaryEntry', () {
    test('matches English, Tamil, and meaning queries', () {
      const entry = DictionaryEntry(
        id: 'bridge',
        english: 'Bridge',
        tamil: 'பாலம்',
        pronunciation: '/paa-lam/',
        partOfSpeech: 'noun',
        meaningEn: 'A link connecting two sides.',
        meaningTa: 'இரு பக்கங்களை இணைக்கும் வழி.',
        exampleEn: 'Language acts as a bridge.',
        exampleTa: 'மொழி பாலமாகச் செயல்படுகிறது.',
        category: 'Everyday',
      );

      expect(entry.matchesQuery('bridge'), isTrue);
      expect(entry.matchesQuery('பாலம்'), isTrue);
      expect(entry.matchesQuery('connecting'), isTrue);
      expect(entry.matchesQuery('mountain'), isFalse);
    });

    test('wordOfTheDay picks deterministically per calendar date', () {
      final first = DictionaryEntry.wordOfTheDay(date: DateTime(2026, 12, 31));
      final sameDay = DictionaryEntry.wordOfTheDay(date: DateTime(2026, 12, 31));
      final nextDay = DictionaryEntry.wordOfTheDay(date: DateTime(2027, 1, 1));

      expect(first.id, sameDay.id);
      expect(nextDay.id, isNot(equals(first.id)));
    });

    test('sample entries include bilingual pronunciation, POS, and synonyms',
        () {
      expect(DictionaryEntry.samples.length, greaterThanOrEqualTo(20));
      for (final entry in DictionaryEntry.samples) {
        expect(entry.pronunciation, isNotEmpty, reason: entry.id);
        expect(entry.pronunciationEn, isNotEmpty, reason: entry.id);
        expect(entry.partOfSpeech, isNotEmpty, reason: entry.id);
        expect(entry.partOfSpeechTa, isNotEmpty, reason: entry.id);
        expect(entry.synonymsEn, isNotEmpty, reason: entry.id);
        expect(entry.synonymsTa, isNotEmpty, reason: entry.id);
        expect(entry.examples.length, greaterThanOrEqualTo(2), reason: entry.id);
        for (final example in entry.examples) {
          expect(example.context, isNotEmpty, reason: entry.id);
          expect(example.english, isNotEmpty, reason: entry.id);
          expect(example.tamil, isNotEmpty, reason: entry.id);
        }
      }
    });

    test('allExamples falls back to primary exampleEn/exampleTa when empty',
        () {
      const entry = DictionaryEntry(
        id: 'sample',
        english: 'Water',
        tamil: 'நீர்',
        pronunciation: '/neer/',
        partOfSpeech: 'noun',
        meaningEn: 'Clear liquid essential for life.',
        meaningTa: 'உயிர்வாழ அவசியமான தெளிவான திரவம்.',
        exampleEn: 'Drink clean water every day.',
        exampleTa: 'தினமும் சுத்தமான நீர் குடிக்கவும்.',
        category: 'Everyday',
      );

      expect(entry.allExamples, hasLength(1));
      expect(entry.allExamples.first.context, 'Everyday');
      expect(entry.allExamples.first.english, 'Drink clean water every day.');
      expect(entry.allExamples.first.tamil, 'தினமும் சுத்தமான நீர் குடிக்கவும்.');
    });

    test('vocabulary categories include all 7 topics with matching entries', () {
      const expected = <String>[
        'Daily Life',
        'Education',
        'Travel',
        'Business',
        'Food',
        'Technology',
        'Communication',
      ];
      expect(
        VocabularyCategory.all.map((c) => c.title).toList(),
        expected,
      );
      for (final category in VocabularyCategory.all) {
        final words = DictionaryEntry.samples
            .where((entry) => entry.category == category.title)
            .toList();
        expect(words.length, greaterThanOrEqualTo(2), reason: category.title);
      }
    });

    test('vocabulary levels balance Beginner, Intermediate, and Advanced words',
        () {
      expect(DictionaryEntry.samples.length, 36);
      for (final level in VocabularyLevel.values) {
        final words = DictionaryEntry.samples
            .where((entry) => entry.level == level)
            .toList();
        expect(words.length, 12, reason: level.label);
        expect(level.labelTa, isNotEmpty);
        expect(level.description, isNotEmpty);
        expect(level.descriptionTa, isNotEmpty);
      }
    });
  });

  group('LearningController', () {
    test('persists language direction, bookmarks, learned words, and searches',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(controller.direction, LanguageDirection.englishToTamil);
      final initialSaved = controller.stats.savedWords;
      final initialLearned = controller.stats.wordsLearned;

      await controller.setDirection(LanguageDirection.tamilToEnglish);
      await controller.toggleBookmark('wisdom');
      await controller.toggleLearned('wisdom');
      await controller.recordSearch('wisdom');

      expect(controller.direction, LanguageDirection.tamilToEnglish);
      expect(controller.isBookmarked('wisdom'), isTrue);
      expect(controller.isLearned('wisdom'), isTrue);
      expect(controller.stats.savedWords, initialSaved + 1);
      expect(controller.stats.wordsLearned, initialLearned + 1);
      expect(controller.stats.searchesToday, 1);

      // Verify state restores in a fresh controller instance
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.direction, LanguageDirection.tamilToEnglish);
      expect(reloaded.isBookmarked('wisdom'), isTrue);
      expect(reloaded.isLearned('wisdom'), isTrue);
      expect(reloaded.stats.searchesToday, 1);
    });

    test('filters search results live and clears cleanly', () async {
      final controller = LearningController();
      await controller.initialize();

      controller.updateSearchQuery('ஒளி');
      expect(controller.searchResults.map((e) => e.id), contains('light'));

      controller.clearSearch();
      expect(controller.searchResults, isEmpty);
    });

    test('supports Tamil Unicode & phonetic search with recent history',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(
        controller.searchTamilToEnglish('அமைதி').map((e) => e.id),
        contains('serenity'),
      );
      expect(
        controller.searchTamilToEnglish('nanri').map((e) => e.id),
        contains('gratitude'),
      );
      expect(controller.searchTamilToEnglish('unknownwordxyz'), isEmpty);

      await controller.recordTamilSearch('அமைதி');
      await controller.recordTamilSearch('ஒளி');
      expect(controller.recentTamilSearches, ['ஒளி', 'அமைதி']);
      expect(controller.stats.searchesToday, 2);

      // Persists across instances
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.recentTamilSearches, ['ஒளி', 'அமைதி']);

      await reloaded.clearRecentTamilSearches();
      expect(reloaded.recentTamilSearches, isEmpty);
    });

    test('supports English word & definition search with recent history',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(
        controller.searchEnglishToTamil('Serenity').map((e) => e.id),
        contains('serenity'),
      );
      expect(
        controller.searchEnglishToTamil('thankful').map((e) => e.id),
        contains('gratitude'),
      );
      expect(controller.searchEnglishToTamil('unknownwordxyz'), isEmpty);

      await controller.recordEnglishSearch('Serenity');
      await controller.recordEnglishSearch('Bridge');
      expect(controller.recentEnglishSearches, ['Bridge', 'Serenity']);
      expect(controller.stats.searchesToday, 2);

      // Deduplicates case-insensitively and moves most recent to front
      await controller.recordEnglishSearch('serenity');
      expect(controller.recentEnglishSearches, ['serenity', 'Bridge']);

      // Persists across instances
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.recentEnglishSearches, ['serenity', 'Bridge']);

      await reloaded.clearRecentEnglishSearches();
      expect(reloaded.recentEnglishSearches, isEmpty);
    });

    test(
        'tracks unified Tamil and English recent searches with persistence and removal',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(controller.recentSearches, isEmpty);

      await controller.recordSearch('Serenity');
      await controller.recordSearch('ஒளி');
      await controller.recordEnglishSearch('Bridge');
      await controller.recordTamilSearch('அமைதி');

      // Newest first with accurate inferred/explicit direction
      expect(
        controller.recentSearches.map((e) => e.query).toList(),
        ['அமைதி', 'Bridge', 'ஒளி', 'Serenity'],
      );
      expect(
        controller.recentSearches.first.direction,
        LanguageDirection.tamilToEnglish,
      );
      expect(
        controller.recentSearches[1].direction,
        LanguageDirection.englishToTamil,
      );

      // Deduplicates case-insensitively and moves to front
      await controller.recordSearch('serenity');
      expect(controller.recentSearches.first.query, 'serenity');
      expect(controller.recentSearches, hasLength(4));

      // Persists across instances
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(
        reloaded.recentSearches.map((e) => e.query).toList(),
        ['serenity', 'அமைதி', 'Bridge', 'ஒளி'],
      );

      // Remove a single item ('Bridge' at index 2)
      await reloaded.removeRecentSearch(reloaded.recentSearches[2]);
      expect(
        reloaded.recentSearches.map((e) => e.query).toList(),
        ['serenity', 'அமைதி', 'ஒளி'],
      );

      // Clear all
      await reloaded.clearAllRecentSearches();
      expect(reloaded.recentSearches, isEmpty);
    });

    test('supports add, remove, clear, and persistence for bookmarks',
        () async {
      final controller = LearningController();
      await controller.initialize();

      // Default bookmark is 'bridge'
      expect(controller.bookmarkedEntries.map((e) => e.id), ['bridge']);

      await controller.addBookmark('serenity');
      await controller.addBookmark('serenity'); // idempotent
      expect(
        controller.bookmarkedEntries.map((e) => e.id),
        containsAll(['bridge', 'serenity']),
      );
      expect(controller.stats.savedWords, 2);

      // Remove one bookmark
      await controller.removeBookmark('bridge');
      expect(controller.isBookmarked('bridge'), isFalse);
      expect(controller.stats.savedWords, 1);

      // Persists across instances
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.bookmarkedEntries.map((e) => e.id), ['serenity']);

      // Clear all bookmarks
      await reloaded.clearBookmarks();
      expect(reloaded.bookmarkedEntries, isEmpty);
      expect(reloaded.stats.savedWords, 0);
    });

    test('persists best quiz scores independently for both directions',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(controller.bestQuizScoreTaEn, 0);
      expect(controller.bestQuizScoreEnTa, 0);

      await controller.recordQuizScore(englishToTamil: true, score: 7);
      await controller.recordQuizScore(englishToTamil: true, score: 4); // ignored
      await controller.recordQuizScore(englishToTamil: false, score: 9);

      expect(controller.bestQuizScoreEnTa, 7);
      expect(controller.bestQuizScoreTaEn, 9);

      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.bestQuizScoreEnTa, 7);
      expect(reloaded.bestQuizScoreTaEn, 9);
    });

    test('FillBlankItem samples have valid bilingual blanks and 4 options', () {
      expect(FillBlankItem.samples.length, greaterThanOrEqualTo(10));
      for (final item in FillBlankItem.samples) {
        expect(item.englishBlank, contains('_____'), reason: item.id);
        expect(item.tamilBlank, contains('_____'), reason: item.id);
        expect(item.englishOptions, hasLength(4), reason: item.id);
        expect(item.tamilOptions, hasLength(4), reason: item.id);
        expect(
          item.englishOptions,
          contains(item.englishAnswer),
          reason: item.id,
        );
        expect(
          item.tamilOptions,
          contains(item.tamilAnswer),
          reason: item.id,
        );
        expect(
          item.englishSentence,
          contains(item.englishAnswer),
          reason: item.id,
        );
        expect(
          item.tamilSentence,
          contains(item.tamilAnswer),
          reason: item.id,
        );
      }
    });

    test(
        'SentenceTranslationItem samples evaluate exact, close, and needsWork grades',
        () {
      expect(SentenceTranslationItem.samples.length, greaterThanOrEqualTo(10));
      for (final item in SentenceTranslationItem.samples) {
        expect(item.tamil, isNotEmpty, reason: item.id);
        expect(item.referenceEnglish, isNotEmpty, reason: item.id);
        expect(item.keywords, isNotEmpty, reason: item.id);
        expect(item.wordBank, isNotEmpty, reason: item.id);
        expect(item.grammarNote, isNotEmpty, reason: item.id);
        expect(
          item.evaluate(item.referenceEnglish).grade,
          TranslationGrade.exact,
          reason: item.id,
        );
      }

      final first = SentenceTranslationItem.samples.first;
      // Case & punctuation insensitive exact match
      expect(first.evaluate('good morning how are you').isExact, isTrue);
      // Accepted alternate answer
      expect(
        first.evaluate('Hello good morning how are you').isExact,
        isTrue,
      );
      // Close match (missing 1 of 5 keywords -> 4/5 = 0.8 >= 0.6)
      final close = first.evaluate('good morning how are');
      expect(close.grade, TranslationGrade.close);
      expect(close.missingKeywords, contains('you'));
      // Needs work
      final weak = first.evaluate('water book');
      expect(weak.grade, TranslationGrade.needsWork);
      expect(weak.missingKeywords, isNotEmpty);
    });

    test('QuizResult computes totals, breakdowns, and tiered feedback', () {
      final s = DictionaryEntry.samples;
      final result = QuizResult(
        quizTitle: 'தமிழ் → EN Quiz',
        isEnglishToTamil: false,
        bestStreak: 2,
        previousBestScore: 1,
        answers: <QuizAnswerRecord>[
          QuizAnswerRecord(entry: s[0], selectedOption: s[0], isCorrect: true),
          QuizAnswerRecord(entry: s[1], selectedOption: s[1], isCorrect: true),
          QuizAnswerRecord(entry: s[2], selectedOption: s[3], isCorrect: false),
        ],
      );

      expect(result.totalQuestions, 3);
      expect(result.correctCount, 2);
      expect(result.incorrectCount, 1);
      expect(result.totalScore, 2);
      expect(result.bestScore, 2);
      expect(result.isNewBestScore, isTrue);
      expect(result.accuracyPercent, 67);
      expect(result.performanceTitle, contains('Good Progress'));
      expect(result.incorrectAnswers.single.entry.id, s[2].id);
      expect(result.performanceTip, isNotEmpty);

      final perfect = QuizResult(
        quizTitle: 'EN → தமிழ் Quiz',
        isEnglishToTamil: true,
        bestStreak: 2,
        answers: <QuizAnswerRecord>[
          QuizAnswerRecord(entry: s[0], selectedOption: s[0], isCorrect: true),
          QuizAnswerRecord(entry: s[1], selectedOption: s[1], isCorrect: true),
        ],
      );
      expect(perfect.accuracyPercent, 100);
      expect(perfect.performanceTitle, contains('Outstanding'));
    });

    test('tracks completed quizzes, accuracy, and 7-day daily activity',
        () async {
      final controller = LearningController();
      await controller.initialize();

      await controller.recordSearch('Serenity');
      await controller.toggleLearned('wisdom');
      await controller.recordQuizScore(
        englishToTamil: false,
        score: 8,
        totalQuestions: 10,
      );
      await controller.recordQuizScore(
        englishToTamil: true,
        score: 4,
        totalQuestions: 5,
      );

      final stats = controller.stats;
      expect(stats.completedQuizzes, 2);
      expect(stats.quizCorrectAnswers, 12);
      expect(stats.quizTotalQuestions, 15);
      expect(stats.overallAccuracyPercent, 80);
      expect(stats.todayActivityCount(), 4);

      final week = stats.last7DaysActivity();
      expect(week, hasLength(7));
      expect(week.last.isToday, isTrue);
      expect(week.last.count, 4);

      // Persists across fresh controller instance
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.stats.completedQuizzes, 2);
      expect(reloaded.stats.overallAccuracyPercent, 80);
      expect(reloaded.stats.todayActivityCount(), 4);
    });

    test(
        'logs studied words, translations, and completed activities in learningHistory',
        () async {
      final controller = LearningController();
      await controller.initialize();

      expect(controller.learningHistory, isEmpty);

      await controller.toggleLearned('wisdom');
      await controller.recordSearch('ஒளி');
      await controller.recordQuizScore(
        englishToTamil: false,
        score: 3,
        totalQuestions: 4,
      );
      await controller.recordCompletedActivity(
        type: LearningActivityType.wordMatch,
        title: 'Tamil ↔ English Match',
        subtitle: 'Matched 5 pairs (100%)',
      );

      expect(controller.learningHistory, hasLength(4));
      expect(
        controller.learningHistory.map((e) => e.type).toList(),
        [
          LearningActivityType.wordMatch,
          LearningActivityType.quiz,
          LearningActivityType.translation,
          LearningActivityType.wordStudied,
        ],
      );
      expect(controller.learningHistory[2].isTamilQuery, isTrue);

      // Persists across instances
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.learningHistory, hasLength(4));

      // Remove single entry & clear all
      final firstId = reloaded.learningHistory.first.id;
      await reloaded.removeHistoryEntry(firstId);
      expect(reloaded.learningHistory, hasLength(3));

      await reloaded.clearLearningHistory();
      expect(reloaded.learningHistory, isEmpty);
    });

    test(
        'daily challenge rotates deterministically and tracks completion & streak',
        () async {
      final day1 = DailyChallenge.selectWordsForDate(
        date: DateTime(2026, 12, 31),
      );
      final day1Again = DailyChallenge.selectWordsForDate(
        date: DateTime(2026, 12, 31),
      );
      final day2 = DailyChallenge.selectWordsForDate(
        date: DateTime(2027, 1, 1),
      );
      expect(day1, hasLength(3));
      expect(day1.map((w) => w.id).toSet(), hasLength(3));
      expect(day1.map((w) => w.id), day1Again.map((w) => w.id));
      expect(day2.map((w) => w.id), isNot(equals(day1.map((w) => w.id))));

      final controller = LearningController();
      await controller.initialize();
      final todayWords = controller.dailyChallenge.words;
      expect(controller.dailyChallenge.isComplete, isFalse);
      expect(controller.challengeStreak, 0);

      for (final word in todayWords) {
        await controller.toggleDailyChallengeWord(word.id);
      }

      expect(controller.dailyChallenge.isComplete, isTrue);
      expect(controller.dailyChallenge.completedCount, 3);
      expect(controller.challengeStreak, 1);
      expect(
        controller.learningHistory.first.title,
        'Daily Challenge Complete',
      );

      // Persists across fresh instance
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.dailyChallenge.isComplete, isTrue);
      expect(reloaded.challengeStreak, 1);

      // Toggling a word off marks incomplete without dropping streak
      await reloaded.toggleDailyChallengeWord(todayWords.first.id);
      expect(reloaded.dailyChallenge.completedCount, 2);
      expect(reloaded.dailyChallenge.isComplete, isFalse);
    });

    test(
        'evaluates achievements, XP, rank, and consecutive-day streak progression',
        () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayKey =
          '${yesterday.year.toString().padLeft(4, '0')}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

      SharedPreferences.setMockInitialValues(<String, Object>{
        'translia_streak_days': 2,
        'translia_last_active_date': yesterdayKey,
      });

      final controller = LearningController();
      await controller.initialize();

      // Trigger today's activity -> increments streak from 2 -> 3!
      await controller.recordSearch('Serenity');
      expect(controller.stats.streakDays, 3);

      // Unlock bookmarks, quiz, accuracy, and daily challenge badges
      await controller.addBookmark('serenity');
      await controller.addBookmark('wisdom');
      await controller.recordQuizScore(
        englishToTamil: false,
        score: 4,
        totalQuestions: 5,
      );
      for (final word in controller.dailyChallenge.words) {
        await controller.toggleDailyChallengeWord(word.id);
      }

      final snap = controller.achievements;
      expect(snap.totalCount, 8);
      expect(
        snap.unlocked.map((b) => b.id),
        containsAll([
          'first_word',
          'word_explorer',
          'collector',
          'first_quiz',
          'sharp_mind',
          'daily_champion',
          'streak_master',
        ]),
      );
      expect(snap.totalXp, greaterThanOrEqualTo(600));
      expect(snap.rankTitle, 'Master');
      expect(snap.achievements.first.tier, AchievementTier.bronze);
    });

    test('resetAllLearningData clears bookmarks, history, and progress locally',
        () async {
      final controller = LearningController();
      await controller.initialize();

      await controller.addBookmark('serenity');
      await controller.recordSearch('Light');
      await controller.recordQuizScore(
        englishToTamil: false,
        score: 4,
        totalQuestions: 5,
      );
      expect(controller.bookmarkedEntries, isNotEmpty);
      expect(controller.learningHistory, isNotEmpty);
      expect(controller.stats.completedQuizzes, 1);

      await controller.resetAllLearningData();

      expect(controller.bookmarkedEntries, isEmpty);
      expect(controller.learningHistory, isEmpty);
      expect(controller.recentSearches, isEmpty);
      expect(controller.stats.wordsLearned, 0);
      expect(controller.stats.completedQuizzes, 0);
      expect(controller.stats.streakDays, 1);
      expect(controller.bestQuizScoreTaEn, 0);
      expect(controller.dailyChallenge.completedCount, 0);

      // Verify cleared state persists in a fresh instance
      final reloaded = LearningController();
      await reloaded.initialize();
      expect(reloaded.bookmarkedEntries, isEmpty);
      expect(reloaded.learningHistory, isEmpty);
      expect(reloaded.stats.completedQuizzes, 0);
    });
  });
}
