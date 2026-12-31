import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';
import '../models/daily_challenge.dart';
import '../models/dictionary_entry.dart';
import '../models/learning_history_entry.dart';
import '../models/learning_stats.dart';
import '../models/recent_search.dart';

/// Holds Translia's home dashboard state: language direction, instant search,
/// daily word, bookmarks, learned words, and persisted learning statistics.
class LearningController extends ChangeNotifier {
  LearningController({List<DictionaryEntry>? entries})
      : _entries = entries ?? DictionaryEntry.samples;

  static const String _directionKey = 'translia_language_direction';
  static const String _bookmarksKey = 'translia_bookmarked_words';
  static const String _learnedKey = 'translia_learned_words';
  static const String _searchesKey = 'translia_searches_today';
  static const String _streakKey = 'translia_streak_days';
  static const String _lastActiveDateKey = 'translia_last_active_date';
  static const String _recentEnglishKey = 'translia_recent_english_searches';
  static const String _recentTamilKey = 'translia_recent_tamil_searches';
  static const String _recentHistoryKey = 'translia_recent_searches_history';
  static const String _bestQuizTaEnKey = 'translia_best_quiz_ta_en';
  static const String _bestQuizEnTaKey = 'translia_best_quiz_en_ta';
  static const String _quizzesCompletedKey = 'translia_quizzes_completed';
  static const String _quizCorrectKey = 'translia_quiz_correct_total';
  static const String _quizTotalKey = 'translia_quiz_questions_total';
  static const String _dailyActivityKey = 'translia_daily_activity_map';
  static const String _learningHistoryKey = 'translia_learning_history_log';
  static const String _challengeDateKey = 'translia_daily_challenge_date';
  static const String _challengeDoneKey = 'translia_daily_challenge_done_ids';
  static const String _challengeStreakKey = 'translia_daily_challenge_streak';
  static const String _challengeLastCompleteKey =
      'translia_daily_challenge_last_complete';
  static final RegExp _tamilUnicode = RegExp(r'[\u0B80-\u0BFF]');

  final List<DictionaryEntry> _entries;

  LanguageDirection _direction = LanguageDirection.englishToTamil;
  String _searchQuery = '';
  final Set<String> _bookmarkedIds = <String>{'bridge'};
  final Set<String> _learnedIds = <String>{'light', 'gratitude'};
  final List<String> _recentEnglishSearches = <String>[];
  final List<String> _recentTamilSearches = <String>[];
  final List<RecentSearchItem> _recentSearches = <RecentSearchItem>[];
  int _searchesToday = 0;
  int _streakDays = 1;
  String? _lastActiveDate;
  int _bestQuizScoreTaEn = 0;
  int _bestQuizScoreEnTa = 0;
  int _completedQuizzes = 0;
  int _quizCorrectTotal = 0;
  int _quizQuestionsTotal = 0;
  final Map<String, int> _dailyActivity = <String, int>{};
  final List<LearningHistoryEntry> _learningHistory = <LearningHistoryEntry>[];
  final Set<String> _dailyChallengeDoneIds = <String>{};
  String _dailyChallengeDate = DailyChallenge.dateKeyFor(DateTime.now());
  String? _dailyChallengeLastCompleteDate;
  int _challengeStreak = 0;
  int _historySeq = 0;
  bool _isInitialized = false;

  LanguageDirection get direction => _direction;
  String get searchQuery => _searchQuery;
  bool get isInitialized => _isInitialized;
  int get bestQuizScoreTaEn => _bestQuizScoreTaEn;
  int get bestQuizScoreEnTa => _bestQuizScoreEnTa;
  int get completedQuizzes => _completedQuizzes;
  int get quizCorrectTotal => _quizCorrectTotal;
  int get quizQuestionsTotal => _quizQuestionsTotal;
  int get challengeStreak => _challengeStreak;
  Map<String, int> get dailyActivity => Map.unmodifiable(_dailyActivity);
  List<LearningHistoryEntry> get learningHistory =>
      List.unmodifiable(_learningHistory);

  DailyChallenge get dailyChallenge {
    final todayKey = DailyChallenge.dateKeyFor(DateTime.now());
    final words = DailyChallenge.selectWordsForDate(entries: _entries);
    return DailyChallenge(
      dateKey: todayKey,
      words: words,
      completedWordIds: _dailyChallengeDate == todayKey
          ? Set<String>.unmodifiable(_dailyChallengeDoneIds)
          : const <String>{},
    );
  }
  List<DictionaryEntry> get entries => List.unmodifiable(_entries);
  List<String> get recentEnglishSearches =>
      List.unmodifiable(_recentEnglishSearches);
  List<String> get recentTamilSearches =>
      List.unmodifiable(_recentTamilSearches);
  List<RecentSearchItem> get recentSearches =>
      List.unmodifiable(_recentSearches);

  List<DictionaryEntry> searchEnglishToTamil(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <DictionaryEntry>[];
    return _entries
        .where((entry) => entry.matchesEnglishQuery(trimmed))
        .toList();
  }

  List<DictionaryEntry> searchTamilToEnglish(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <DictionaryEntry>[];
    return _entries
        .where((entry) => entry.matchesTamilQuery(trimmed))
        .toList();
  }

  DictionaryEntry get dailyWord =>
      DictionaryEntry.wordOfTheDay(entries: _entries);

  List<DictionaryEntry> get searchResults {
    final trimmed = _searchQuery.trim();
    if (trimmed.isEmpty) return const <DictionaryEntry>[];
    return _entries.where((entry) => entry.matchesQuery(trimmed)).toList();
  }

  bool isBookmarked(String id) => _bookmarkedIds.contains(id);
  bool isLearned(String id) => _learnedIds.contains(id);

  /// Returns all bookmarked dictionary entries in catalog order.
  List<DictionaryEntry> get bookmarkedEntries =>
      _entries.where((entry) => _bookmarkedIds.contains(entry.id)).toList();

  AchievementSnapshot get achievements => AchievementSnapshot.evaluate(
        wordsLearned: _learnedIds.length,
        savedWords: _bookmarkedIds.length,
        completedQuizzes: _completedQuizzes,
        overallAccuracyPercent: stats.overallAccuracyPercent,
        streakDays: _streakDays,
        challengeStreak: _challengeStreak,
      );

  LearningStats get stats => LearningStats(
        wordsLearned: _learnedIds.length,
        streakDays: _streakDays,
        savedWords: _bookmarkedIds.length,
        searchesToday: _searchesToday,
        completedQuizzes: _completedQuizzes,
        quizCorrectAnswers: _quizCorrectTotal,
        quizTotalQuestions: _quizQuestionsTotal,
        totalVocabulary: _entries.length,
        dailyActivity: Map<String, int>.unmodifiable(_dailyActivity),
      );

  /// Loads saved dashboard state from [SharedPreferences].
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDir = prefs.getString(_directionKey);
      if (savedDir == LanguageDirection.tamilToEnglish.name) {
        _direction = LanguageDirection.tamilToEnglish;
      } else {
        _direction = LanguageDirection.englishToTamil;
      }

      final savedBookmarks = prefs.getStringList(_bookmarksKey);
      if (savedBookmarks != null) {
        _bookmarkedIds
          ..clear()
          ..addAll(savedBookmarks);
      }

      final savedLearned = prefs.getStringList(_learnedKey);
      if (savedLearned != null) {
        _learnedIds
          ..clear()
          ..addAll(savedLearned);
      }

      _searchesToday = prefs.getInt(_searchesKey) ?? 0;
      _streakDays = prefs.getInt(_streakKey) ?? 1;
      _lastActiveDate = prefs.getString(_lastActiveDateKey);
      _bestQuizScoreTaEn = prefs.getInt(_bestQuizTaEnKey) ?? 0;
      _bestQuizScoreEnTa = prefs.getInt(_bestQuizEnTaKey) ?? 0;
      _completedQuizzes = prefs.getInt(_quizzesCompletedKey) ?? 0;
      _quizCorrectTotal = prefs.getInt(_quizCorrectKey) ?? 0;
      _quizQuestionsTotal = prefs.getInt(_quizTotalKey) ?? 0;

      final savedActivity = prefs.getString(_dailyActivityKey);
      if (savedActivity != null) {
        try {
          final decoded = jsonDecode(savedActivity) as Map<String, dynamic>;
          _dailyActivity.clear();
          decoded.forEach((key, value) {
            if (value is int) {
              _dailyActivity[key] = value;
            }
          });
        } catch (_) {
          // Ignore corrupted activity payload cleanly.
        }
      }

      final savedLearningHistory = prefs.getStringList(_learningHistoryKey);
      if (savedLearningHistory != null) {
        _learningHistory.clear();
        for (final raw in savedLearningHistory) {
          try {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final item = LearningHistoryEntry.fromJson(map);
            if (item.title.isNotEmpty) {
              _learningHistory.add(item);
            }
          } catch (_) {
            // Skip malformed history items gracefully.
          }
        }
      }

      final savedRecentEnglish = prefs.getStringList(_recentEnglishKey);
      if (savedRecentEnglish != null) {
        _recentEnglishSearches
          ..clear()
          ..addAll(savedRecentEnglish);
      }

      final savedRecentTamil = prefs.getStringList(_recentTamilKey);
      if (savedRecentTamil != null) {
        _recentTamilSearches
          ..clear()
          ..addAll(savedRecentTamil);
      }

      final savedHistory = prefs.getStringList(_recentHistoryKey);
      if (savedHistory != null) {
        _recentSearches.clear();
        for (final raw in savedHistory) {
          try {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final item = RecentSearchItem.fromJson(map);
            if (item.query.isNotEmpty) {
              _recentSearches.add(item);
            }
          } catch (_) {
            // Skip corrupted history entries gracefully.
          }
        }
      } else {
        // Seed unified history from any previously saved directional lists.
        final now = DateTime.now();
        for (final term in _recentEnglishSearches) {
          _recentSearches.add(
            RecentSearchItem(
              query: term,
              direction: LanguageDirection.englishToTamil,
              searchedAt: now,
            ),
          );
        }
        for (final term in _recentTamilSearches) {
          _recentSearches.add(
            RecentSearchItem(
              query: term,
              direction: LanguageDirection.tamilToEnglish,
              searchedAt: now,
            ),
          );
        }
        if (_recentSearches.length > 10) {
          _recentSearches.removeRange(10, _recentSearches.length);
        }
      }

      final todayKey = DailyChallenge.dateKeyFor(DateTime.now());
      final savedChallengeDate = prefs.getString(_challengeDateKey);
      _dailyChallengeDate = todayKey;
      _dailyChallengeDoneIds.clear();
      if (savedChallengeDate == todayKey) {
        final savedDone = prefs.getStringList(_challengeDoneKey);
        if (savedDone != null) {
          _dailyChallengeDoneIds.addAll(savedDone);
        }
      }
      _challengeStreak = prefs.getInt(_challengeStreakKey) ?? 0;
      _dailyChallengeLastCompleteDate =
          prefs.getString(_challengeLastCompleteKey);
    } catch (_) {
      // Keep sensible offline defaults if storage is unavailable.
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setDirection(LanguageDirection direction) async {
    if (_direction == direction) return;
    _direction = direction;
    notifyListeners();
    await _persistString(_directionKey, direction.name);
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> _addUnifiedRecentSearch(
    String query,
    LanguageDirection direction,
  ) async {
    final lower = query.toLowerCase();
    _recentSearches.removeWhere(
      (item) => item.query.toLowerCase() == lower && item.direction == direction,
    );
    _recentSearches.insert(
      0,
      RecentSearchItem(
        query: query,
        direction: direction,
        searchedAt: DateTime.now(),
      ),
    );
    if (_recentSearches.length > 10) {
      _recentSearches.removeRange(10, _recentSearches.length);
    }
    await _persistStringList(
      _recentHistoryKey,
      _recentSearches.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> _recordDailyActivity([int delta = 1]) async {
    final now = DateTime.now();
    final key = LearningStats.formatDateKey(now);
    _dailyActivity[key] = (_dailyActivity[key] ?? 0) + delta;

    // Update consecutive active-day streak.
    if (_lastActiveDate != key) {
      final yesterdayKey = LearningStats.formatDateKey(
        now.subtract(const Duration(days: 1)),
      );
      if (_lastActiveDate == yesterdayKey) {
        _streakDays += 1;
      } else if (_lastActiveDate != null) {
        _streakDays = 1;
      } else if (_streakDays < 1) {
        _streakDays = 1;
      }
      _lastActiveDate = key;
      await _persistInt(_streakKey, _streakDays);
      await _persistString(_lastActiveDateKey, key);
    }

    // Keep only the most recent 30 days to keep storage compact.
    if (_dailyActivity.length > 30) {
      final sortedKeys = _dailyActivity.keys.toList()..sort();
      for (final oldKey in sortedKeys.take(_dailyActivity.length - 30)) {
        _dailyActivity.remove(oldKey);
      }
    }
    await _persistString(_dailyActivityKey, jsonEncode(_dailyActivity));
  }

  String _nextHistoryId() {
    _historySeq += 1;
    return '${DateTime.now().microsecondsSinceEpoch}_$_historySeq';
  }

  Future<void> recordHistoryEntry(LearningHistoryEntry entry) async {
    _learningHistory.insert(0, entry);
    if (_learningHistory.length > 50) {
      _learningHistory.removeRange(50, _learningHistory.length);
    }
    notifyListeners();
    await _persistStringList(
      _learningHistoryKey,
      _learningHistory.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> removeHistoryEntry(String id) async {
    final before = _learningHistory.length;
    _learningHistory.removeWhere((item) => item.id == id);
    if (_learningHistory.length == before) return;
    notifyListeners();
    await _persistStringList(
      _learningHistoryKey,
      _learningHistory.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> clearLearningHistory() async {
    if (_learningHistory.isEmpty) return;
    _learningHistory.clear();
    notifyListeners();
    await _persistStringList(_learningHistoryKey, const <String>[]);
  }

  /// Clears all locally persisted bookmarks, search & learning history, quiz
  /// totals, daily challenge state, and streak progress.
  Future<void> resetAllLearningData() async {
    _bookmarkedIds.clear();
    _learnedIds.clear();
    _recentEnglishSearches.clear();
    _recentTamilSearches.clear();
    _recentSearches.clear();
    _learningHistory.clear();
    _dailyActivity.clear();
    _dailyChallengeDoneIds.clear();
    _dailyChallengeLastCompleteDate = null;
    _searchesToday = 0;
    _streakDays = 1;
    _lastActiveDate = null;
    _bestQuizScoreTaEn = 0;
    _bestQuizScoreEnTa = 0;
    _completedQuizzes = 0;
    _quizCorrectTotal = 0;
    _quizQuestionsTotal = 0;
    _challengeStreak = 0;
    _searchQuery = '';
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      // Persist empty lists so defaults ('bridge', 'light', 'gratitude') do not
      // reappear on the next launch after an explicit user reset.
      await prefs.setStringList(_bookmarksKey, const <String>[]);
      await prefs.setStringList(_learnedKey, const <String>[]);
      for (final key in const <String>[
        _searchesKey,
        _streakKey,
        _lastActiveDateKey,
        _recentEnglishKey,
        _recentTamilKey,
        _recentHistoryKey,
        _bestQuizTaEnKey,
        _bestQuizEnTaKey,
        _quizzesCompletedKey,
        _quizCorrectKey,
        _quizTotalKey,
        _dailyActivityKey,
        _learningHistoryKey,
        _challengeDateKey,
        _challengeDoneKey,
        _challengeStreakKey,
        _challengeLastCompleteKey,
      ]) {
        await prefs.remove(key);
      }
    } catch (_) {}
  }

  Future<void> recordSearch(String query) async {
    final trimmed = query.trim();
    _searchQuery = trimmed;
    if (trimmed.isNotEmpty) {
      _searchesToday += 1;
      await _persistInt(_searchesKey, _searchesToday);
      await _recordDailyActivity();
      final isTamil = _tamilUnicode.hasMatch(trimmed);
      final inferredDirection = isTamil
          ? LanguageDirection.tamilToEnglish
          : _direction;
      await _addUnifiedRecentSearch(trimmed, inferredDirection);
      await recordHistoryEntry(
        LearningHistoryEntry(
          id: _nextHistoryId(),
          type: LearningActivityType.translation,
          title: trimmed,
          subtitle: inferredDirection.title,
          timestamp: DateTime.now(),
          isTamilQuery: inferredDirection == LanguageDirection.tamilToEnglish,
        ),
      );
      return;
    }
    notifyListeners();
  }

  Future<void> recordEnglishSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _searchesToday += 1;
    final lower = trimmed.toLowerCase();
    _recentEnglishSearches.removeWhere((item) => item.toLowerCase() == lower);
    _recentEnglishSearches.insert(0, trimmed);
    if (_recentEnglishSearches.length > 6) {
      _recentEnglishSearches.removeRange(6, _recentEnglishSearches.length);
    }
    await _addUnifiedRecentSearch(trimmed, LanguageDirection.englishToTamil);
    await _recordDailyActivity();
    await _persistInt(_searchesKey, _searchesToday);
    await _persistStringList(_recentEnglishKey, _recentEnglishSearches);
    await recordHistoryEntry(
      LearningHistoryEntry(
        id: _nextHistoryId(),
        type: LearningActivityType.translation,
        title: trimmed,
        subtitle: LanguageDirection.englishToTamil.title,
        timestamp: DateTime.now(),
        isTamilQuery: false,
      ),
    );
  }

  Future<void> clearRecentEnglishSearches() async {
    if (_recentEnglishSearches.isEmpty) return;
    _recentEnglishSearches.clear();
    notifyListeners();
    await _persistStringList(_recentEnglishKey, const <String>[]);
  }

  Future<void> recordTamilSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _searchesToday += 1;
    _recentTamilSearches.removeWhere((item) => item == trimmed);
    _recentTamilSearches.insert(0, trimmed);
    if (_recentTamilSearches.length > 6) {
      _recentTamilSearches.removeRange(6, _recentTamilSearches.length);
    }
    await _addUnifiedRecentSearch(trimmed, LanguageDirection.tamilToEnglish);
    await _recordDailyActivity();
    await _persistInt(_searchesKey, _searchesToday);
    await _persistStringList(_recentTamilKey, _recentTamilSearches);
    await recordHistoryEntry(
      LearningHistoryEntry(
        id: _nextHistoryId(),
        type: LearningActivityType.translation,
        title: trimmed,
        subtitle: LanguageDirection.tamilToEnglish.title,
        timestamp: DateTime.now(),
        isTamilQuery: true,
      ),
    );
  }

  Future<void> removeRecentSearch(RecentSearchItem target) async {
    final lower = target.query.toLowerCase();
    final before = _recentSearches.length;
    _recentSearches.removeWhere(
      (item) =>
          item.query.toLowerCase() == lower &&
          item.direction == target.direction,
    );
    if (_recentSearches.length == before) return;
    notifyListeners();
    await _persistStringList(
      _recentHistoryKey,
      _recentSearches.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> clearAllRecentSearches() async {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
    await _persistStringList(_recentHistoryKey, const <String>[]);
  }

  Future<void> clearRecentTamilSearches() async {
    if (_recentTamilSearches.isEmpty) return;
    _recentTamilSearches.clear();
    notifyListeners();
    await _persistStringList(_recentTamilKey, const <String>[]);
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> toggleBookmark(String id) async {
    if (!_bookmarkedIds.remove(id)) {
      _bookmarkedIds.add(id);
    }
    notifyListeners();
    await _persistStringList(_bookmarksKey, _bookmarkedIds.toList());
  }

  Future<void> addBookmark(String id) async {
    if (!_bookmarkedIds.add(id)) return;
    notifyListeners();
    await _persistStringList(_bookmarksKey, _bookmarkedIds.toList());
  }

  Future<void> removeBookmark(String id) async {
    if (!_bookmarkedIds.remove(id)) return;
    notifyListeners();
    await _persistStringList(_bookmarksKey, _bookmarkedIds.toList());
  }

  Future<void> clearBookmarks() async {
    if (_bookmarkedIds.isEmpty) return;
    _bookmarkedIds.clear();
    notifyListeners();
    await _persistStringList(_bookmarksKey, const <String>[]);
  }

  /// Saves quiz completion metrics, updates overall accuracy totals, records
  /// daily learning activity, and updates the direction high score.
  Future<void> recordQuizScore({
    required bool englishToTamil,
    required int score,
    int totalQuestions = 0,
  }) async {
    _completedQuizzes += 1;
    if (totalQuestions > 0) {
      _quizCorrectTotal += score;
      _quizQuestionsTotal += totalQuestions;
      await _persistInt(_quizCorrectKey, _quizCorrectTotal);
      await _persistInt(_quizTotalKey, _quizQuestionsTotal);
    }
    await _persistInt(_quizzesCompletedKey, _completedQuizzes);
    await _recordDailyActivity();

    if (englishToTamil) {
      if (score > _bestQuizScoreEnTa) {
        _bestQuizScoreEnTa = score;
        await _persistInt(_bestQuizEnTaKey, score);
      }
    } else {
      if (score > _bestQuizScoreTaEn) {
        _bestQuizScoreTaEn = score;
        await _persistInt(_bestQuizTaEnKey, score);
      }
    }
    final pct = totalQuestions > 0
        ? ' (${((score / totalQuestions) * 100).round()}%)'
        : '';
    await recordHistoryEntry(
      LearningHistoryEntry(
        id: _nextHistoryId(),
        type: LearningActivityType.quiz,
        title: englishToTamil ? 'EN → தமிழ் Quiz' : 'தமிழ் → EN Quiz',
        subtitle: totalQuestions > 0
            ? 'Score: $score / $totalQuestions$pct'
            : 'Score: $score',
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> recordCompletedActivity({
    required LearningActivityType type,
    required String title,
    required String subtitle,
    String? detail,
  }) async {
    await _recordDailyActivity();
    await recordHistoryEntry(
      LearningHistoryEntry(
        id: _nextHistoryId(),
        type: type,
        title: title,
        subtitle: subtitle,
        detail: detail,
        timestamp: DateTime.now(),
      ),
    );
  }

  /// Toggles completion for a word in today's [DailyChallenge], updating
  /// streak, daily activity, learned status, and learning history.
  Future<void> toggleDailyChallengeWord(String id) async {
    final todayKey = DailyChallenge.dateKeyFor(DateTime.now());
    if (_dailyChallengeDate != todayKey) {
      _dailyChallengeDate = todayKey;
      _dailyChallengeDoneIds.clear();
    }

    final words = DailyChallenge.selectWordsForDate(entries: _entries);
    final added = _dailyChallengeDoneIds.add(id);
    if (!added) {
      _dailyChallengeDoneIds.remove(id);
    } else {
      await _recordDailyActivity();
      _learnedIds.add(id);
      await _persistStringList(_learnedKey, _learnedIds.toList());
    }

    await _persistString(_challengeDateKey, _dailyChallengeDate);
    await _persistStringList(
      _challengeDoneKey,
      _dailyChallengeDoneIds.toList(),
    );

    final allDone = words.isNotEmpty &&
        words.every((w) => _dailyChallengeDoneIds.contains(w.id));
    if (added && allDone && _dailyChallengeLastCompleteDate != todayKey) {
      final yesterdayKey = DailyChallenge.dateKeyFor(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      _challengeStreak = _dailyChallengeLastCompleteDate == yesterdayKey
          ? _challengeStreak + 1
          : 1;
      _dailyChallengeLastCompleteDate = todayKey;
      await _persistInt(_challengeStreakKey, _challengeStreak);
      await _persistString(_challengeLastCompleteKey, todayKey);
      await recordHistoryEntry(
        LearningHistoryEntry(
          id: _nextHistoryId(),
          type: LearningActivityType.wordStudied,
          title: 'Daily Challenge Complete',
          subtitle: 'Completed ${words.length} daily Tamil–English words',
          detail: 'Streak: ${_challengeStreak}d',
          timestamp: DateTime.now(),
        ),
      );
      return;
    }

    notifyListeners();
  }

  Future<void> toggleLearned(String id) async {
    final added = _learnedIds.add(id);
    if (!added) {
      _learnedIds.remove(id);
      notifyListeners();
    } else {
      await _recordDailyActivity();
      DictionaryEntry? match;
      for (final entry in _entries) {
        if (entry.id == id) {
          match = entry;
          break;
        }
      }
      if (match != null) {
        await recordHistoryEntry(
          LearningHistoryEntry(
            id: _nextHistoryId(),
            type: LearningActivityType.wordStudied,
            title: match.english,
            subtitle: match.tamil,
            entryId: match.id,
            detail: match.level.label,
            timestamp: DateTime.now(),
          ),
        );
      } else {
        notifyListeners();
      }
    }
    await _persistStringList(_learnedKey, _learnedIds.toList());
  }

  Future<void> _persistString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> _persistInt(String key, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, value);
    } catch (_) {}
  }

  Future<void> _persistStringList(String key, List<String> value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(key, value);
    } catch (_) {}
  }
}
