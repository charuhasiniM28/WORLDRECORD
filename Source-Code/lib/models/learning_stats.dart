/// Snapshot of a learner's bilingual dictionary progress.
class LearningStats {
  const LearningStats({
    required this.wordsLearned,
    required this.streakDays,
    required this.savedWords,
    required this.searchesToday,
    this.dailyGoal = 10,
  });

  final int wordsLearned;
  final int streakDays;
  final int savedWords;
  final int searchesToday;
  final int dailyGoal;

  double get goalProgress {
    if (dailyGoal <= 0) return 0;
    return (wordsLearned / dailyGoal).clamp(0.0, 1.0);
  }

  int get goalPercent => (goalProgress * 100).round();
}
