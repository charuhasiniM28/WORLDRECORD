/// Single day entry in the 7-day learning activity chart.
class DailyActivityPoint {
  const DailyActivityPoint({
    required this.dateKey,
    required this.weekdayLabel,
    required this.count,
    required this.isToday,
  });

  final String dateKey;
  final String weekdayLabel;
  final int count;
  final bool isToday;
}

/// Snapshot of a learner's bilingual dictionary, quiz, and daily activity
/// progress.
class LearningStats {
  const LearningStats({
    required this.wordsLearned,
    required this.streakDays,
    required this.savedWords,
    required this.searchesToday,
    this.dailyGoal = 10,
    this.completedQuizzes = 0,
    this.quizCorrectAnswers = 0,
    this.quizTotalQuestions = 0,
    this.totalVocabulary = 36,
    this.dailyActivity = const <String, int>{},
  });

  final int wordsLearned;
  final int streakDays;
  final int savedWords;
  final int searchesToday;
  final int dailyGoal;
  final int completedQuizzes;
  final int quizCorrectAnswers;
  final int quizTotalQuestions;
  final int totalVocabulary;
  final Map<String, int> dailyActivity;

  double get goalProgress {
    if (dailyGoal <= 0) return 0;
    return (wordsLearned / dailyGoal).clamp(0.0, 1.0);
  }

  int get goalPercent => (goalProgress * 100).round();

  double get masteryProgress {
    if (totalVocabulary <= 0) return 0;
    return (wordsLearned / totalVocabulary).clamp(0.0, 1.0);
  }

  int get masteryPercent => (masteryProgress * 100).round();

  int get overallAccuracyPercent {
    if (quizTotalQuestions <= 0) return 0;
    return ((quizCorrectAnswers / quizTotalQuestions) * 100).round();
  }

  /// Formats [date] as `YYYY-MM-DD` for stable local storage keys.
  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int todayActivityCount({DateTime? referenceDate}) {
    final key = formatDateKey(referenceDate ?? DateTime.now());
    return dailyActivity[key] ?? 0;
  }

  /// Returns ordered activity points from 6 days ago through [referenceDate].
  List<DailyActivityPoint> last7DaysActivity({DateTime? referenceDate}) {
    const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = referenceDate ?? DateTime.now();
    final todayKey = formatDateKey(today);

    return List<DailyActivityPoint>.generate(7, (index) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - index));
      final key = formatDateKey(day);
      return DailyActivityPoint(
        dateKey: key,
        weekdayLabel: weekdays[day.weekday - 1],
        count: dailyActivity[key] ?? 0,
        isToday: key == todayKey,
      );
    });
  }
}
