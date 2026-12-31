import 'dictionary_entry.dart';
import 'learning_stats.dart';

/// Represents a learner's daily set of Tamil–English vocabulary words with
/// example sentences and per-word completion tracking.
class DailyChallenge {
  const DailyChallenge({
    required this.dateKey,
    required this.words,
    required this.completedWordIds,
  });

  final String dateKey;
  final List<DictionaryEntry> words;
  final Set<String> completedWordIds;

  int get totalCount => words.length;

  int get completedCount =>
      words.where((w) => completedWordIds.contains(w.id)).length;

  double get progress =>
      totalCount == 0 ? 0.0 : (completedCount / totalCount).clamp(0.0, 1.0);

  int get progressPercent => (progress * 100).round();

  bool get isComplete => totalCount > 0 && completedCount >= totalCount;

  bool isWordCompleted(String id) => completedWordIds.contains(id);

  /// Deterministically picks [count] distinct vocabulary words for [date] so
  /// every day offers a consistent fresh challenge.
  static List<DictionaryEntry> selectWordsForDate({
    DateTime? date,
    List<DictionaryEntry> entries = DictionaryEntry.samples,
    int count = 3,
  }) {
    if (entries.isEmpty) return const <DictionaryEntry>[];
    final day = date ?? DateTime.now();
    final dayIndex =
        DateTime(day.year, day.month, day.day).difference(DateTime(2026)).inDays;
    final safeCount = count.clamp(1, entries.length);
    final start = ((dayIndex * safeCount) % entries.length + entries.length) %
        entries.length;

    return List<DictionaryEntry>.generate(safeCount, (offset) {
      return entries[(start + offset) % entries.length];
    });
  }

  static String dateKeyFor(DateTime date) => LearningStats.formatDateKey(date);
}
