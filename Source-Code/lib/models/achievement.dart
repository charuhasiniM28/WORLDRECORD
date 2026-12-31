/// Rarity tier for Translia's bilingual learning badges.
enum AchievementTier {
  bronze,
  silver,
  gold,
  platinum,
}

extension AchievementTierX on AchievementTier {
  String get label => switch (this) {
        AchievementTier.bronze => 'Bronze',
        AchievementTier.silver => 'Silver',
        AchievementTier.gold => 'Gold',
        AchievementTier.platinum => 'Platinum',
      };
}

/// A single unlockable badge with live progress and an XP reward.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.titleTa,
    required this.description,
    required this.tier,
    required this.rewardXp,
    required this.rewardLabel,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String titleTa;
  final String description;
  final AchievementTier tier;
  final int rewardXp;
  final String rewardLabel;
  final int current;
  final int target;

  bool get isUnlocked => current >= target;

  double get progress =>
      target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);

  int get progressPercent => (progress * 100).round();
}

/// Aggregated streak, XP, rank, and badge snapshot computed from a learner's
/// live Translia progress.
class AchievementSnapshot {
  const AchievementSnapshot({
    required this.achievements,
    required this.totalXp,
    required this.streakDays,
    required this.challengeStreak,
  });

  final List<Achievement> achievements;
  final int totalXp;
  final int streakDays;
  final int challengeStreak;

  List<Achievement> get unlocked =>
      achievements.where((a) => a.isUnlocked).toList();

  List<Achievement> get locked =>
      achievements.where((a) => !a.isUnlocked).toList();

  int get unlockedCount => unlocked.length;
  int get totalCount => achievements.length;

  int get rankLevel {
    if (totalXp >= 600) return 5;
    if (totalXp >= 350) return 4;
    if (totalXp >= 180) return 3;
    if (totalXp >= 75) return 2;
    return 1;
  }

  String get rankTitle => switch (rankLevel) {
        5 => 'Master',
        4 => 'Scholar',
        3 => 'Apprentice',
        2 => 'Explorer',
        _ => 'Newcomer',
      };

  String get rankTitleTa => switch (rankLevel) {
        5 => 'மேதை',
        4 => 'அறிஞர்',
        3 => 'பயிலுநர்',
        2 => 'ஆய்வாளர்',
        _ => 'புதியவர்',
      };

  int get currentRankFloorXp => switch (rankLevel) {
        5 => 600,
        4 => 350,
        3 => 180,
        2 => 75,
        _ => 0,
      };

  int get nextRankXp => switch (rankLevel) {
        5 => 600,
        4 => 600,
        3 => 350,
        2 => 180,
        _ => 75,
      };

  double get rankProgress {
    if (rankLevel == 5) return 1.0;
    final span = nextRankXp - currentRankFloorXp;
    if (span <= 0) return 1.0;
    return ((totalXp - currentRankFloorXp) / span).clamp(0.0, 1.0);
  }

  /// Evaluates all 8 badges and computes total XP from live learner metrics.
  factory AchievementSnapshot.evaluate({
    required int wordsLearned,
    required int savedWords,
    required int completedQuizzes,
    required int overallAccuracyPercent,
    required int streakDays,
    required int challengeStreak,
  }) {
    final badges = <Achievement>[
      Achievement(
        id: 'first_word',
        title: 'First Step',
        titleTa: 'முதல் அடி',
        description: 'Learn your first vocabulary word.',
        tier: AchievementTier.bronze,
        rewardXp: 25,
        rewardLabel: 'Starter Seal',
        current: wordsLearned,
        target: 1,
      ),
      Achievement(
        id: 'word_explorer',
        title: 'Word Explorer',
        titleTa: 'சொல் ஆய்வாளர்',
        description: 'Master 5 Tamil–English words.',
        tier: AchievementTier.silver,
        rewardXp: 75,
        rewardLabel: 'Explorer Emblem',
        current: wordsLearned,
        target: 5,
      ),
      Achievement(
        id: 'vocab_scholar',
        title: 'Vocab Scholar',
        titleTa: 'சொல் அறிஞர்',
        description: 'Master 15 vocabulary words.',
        tier: AchievementTier.gold,
        rewardXp: 150,
        rewardLabel: 'Scholar Crest',
        current: wordsLearned,
        target: 15,
      ),
      Achievement(
        id: 'collector',
        title: 'Word Collector',
        titleTa: 'சொல் சேகரிப்பாளர்',
        description: 'Bookmark 3 favorite words for review.',
        tier: AchievementTier.bronze,
        rewardXp: 25,
        rewardLabel: 'Bookmark Ribbon',
        current: savedWords,
        target: 3,
      ),
      Achievement(
        id: 'first_quiz',
        title: 'Quiz Starter',
        titleTa: 'வினாடி வினா தொடக்கம்',
        description: 'Complete your first translation quiz.',
        tier: AchievementTier.bronze,
        rewardXp: 30,
        rewardLabel: 'Quiz Star',
        current: completedQuizzes,
        target: 1,
      ),
      Achievement(
        id: 'sharp_mind',
        title: 'Sharp Mind',
        titleTa: 'கூர்மை அறிவு',
        description: 'Reach 80% accuracy in completed quizzes.',
        tier: AchievementTier.gold,
        rewardXp: 120,
        rewardLabel: 'Precision Medal',
        current: completedQuizzes > 0 ? overallAccuracyPercent : 0,
        target: 80,
      ),
      Achievement(
        id: 'daily_champion',
        title: 'Daily Champion',
        titleTa: 'தினசரி வெற்றியாளர்',
        description: 'Complete a full Daily Challenge.',
        tier: AchievementTier.silver,
        rewardXp: 100,
        rewardLabel: 'Daily Trophy',
        current: challengeStreak,
        target: 1,
      ),
      Achievement(
        id: 'streak_master',
        title: 'Streak Master',
        titleTa: 'தொடர் முயற்சியாளர்',
        description: 'Maintain a 3-day learning streak.',
        tier: AchievementTier.platinum,
        rewardXp: 250,
        rewardLabel: 'Flame Crown',
        current: streakDays,
        target: 3,
      ),
    ];

    final badgeXp = badges
        .where((b) => b.isUnlocked)
        .fold<int>(0, (sum, b) => sum + b.rewardXp);
    final activityXp =
        (wordsLearned * 10) + (completedQuizzes * 20) + (challengeStreak * 25);

    return AchievementSnapshot(
      achievements: badges,
      totalXp: badgeXp + activityXp,
      streakDays: streakDays,
      challengeStreak: challengeStreak,
    );
  }
}
