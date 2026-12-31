import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dictionary_entry.dart';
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
  static const String _recentEnglishKey = 'translia_recent_english_searches';
  static const String _recentTamilKey = 'translia_recent_tamil_searches';
  static const String _recentHistoryKey = 'translia_recent_searches_history';
  static const String _bestQuizTaEnKey = 'translia_best_quiz_ta_en';
  static const String _bestQuizEnTaKey = 'translia_best_quiz_en_ta';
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
  int _bestQuizScoreTaEn = 0;
  int _bestQuizScoreEnTa = 0;
  bool _isInitialized = false;

  LanguageDirection get direction => _direction;
  String get searchQuery => _searchQuery;
  bool get isInitialized => _isInitialized;
  int get bestQuizScoreTaEn => _bestQuizScoreTaEn;
  int get bestQuizScoreEnTa => _bestQuizScoreEnTa;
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

  LearningStats get stats => LearningStats(
        wordsLearned: _learnedIds.length,
        streakDays: _streakDays,
        savedWords: _bookmarkedIds.length,
        searchesToday: _searchesToday,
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
      _bestQuizScoreTaEn = prefs.getInt(_bestQuizTaEnKey) ?? 0;
      _bestQuizScoreEnTa = prefs.getInt(_bestQuizEnTaKey) ?? 0;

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

  Future<void> recordSearch(String query) async {
    final trimmed = query.trim();
    _searchQuery = trimmed;
    if (trimmed.isNotEmpty) {
      _searchesToday += 1;
      await _persistInt(_searchesKey, _searchesToday);
      final inferredDirection = _tamilUnicode.hasMatch(trimmed)
          ? LanguageDirection.tamilToEnglish
          : _direction;
      await _addUnifiedRecentSearch(trimmed, inferredDirection);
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
    notifyListeners();
    await _persistInt(_searchesKey, _searchesToday);
    await _persistStringList(_recentEnglishKey, _recentEnglishSearches);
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
    notifyListeners();
    await _persistInt(_searchesKey, _searchesToday);
    await _persistStringList(_recentTamilKey, _recentTamilSearches);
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

  /// Saves a new high score for the specified quiz direction (`tamilToEnglish`
  /// when [englishToTamil] is false, `englishToTamil` when true).
  Future<void> recordQuizScore({
    required bool englishToTamil,
    required int score,
  }) async {
    if (englishToTamil) {
      if (score <= _bestQuizScoreEnTa) return;
      _bestQuizScoreEnTa = score;
      notifyListeners();
      await _persistInt(_bestQuizEnTaKey, score);
    } else {
      if (score <= _bestQuizScoreTaEn) return;
      _bestQuizScoreTaEn = score;
      notifyListeners();
      await _persistInt(_bestQuizTaEnKey, score);
    }
  }

  Future<void> toggleLearned(String id) async {
    if (!_learnedIds.remove(id)) {
      _learnedIds.add(id);
    }
    notifyListeners();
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
