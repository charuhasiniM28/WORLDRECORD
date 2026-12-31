import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/learning_stats.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';

/// Dedicated Learning Progress Dashboard presenting vocabulary mastery,
/// learned words, completed quizzes, overall accuracy, level breakdown, and
/// a 7-day daily learning activity chart.
class ProgressDashboardScreen extends StatelessWidget {
  const ProgressDashboardScreen({
    super.key,
    required this.controller,
  });

  final LearningController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.stats;
        final weekPoints = stats.last7DaysActivity();
        final todayCount = stats.todayActivityCount();
        final maxActivity = weekPoints.fold<int>(
          1,
          (prev, point) => math.max(prev, point.count),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learning Progress · கற்றல் முன்னேற்றம்'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    // Hero Mastery Overview Card
                    TransliaCard(
                      variant: TransliaCardVariant.gradient,
                      padding: AppSpacing.cardPadding,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 92,
                            height: 92,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: stats.masteryProgress,
                                    strokeWidth: 8,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.22),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                                Text(
                                  '${stats.masteryPercent}%',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSpacing.hGapMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LanguageBadge(
                                  label: 'Vocabulary Mastery',
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.2),
                                  foregroundColor: Colors.white,
                                ),
                                AppSpacing.gapXs,
                                Text(
                                  '${stats.wordsLearned} of ${stats.totalVocabulary} words',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${stats.streakDays}-day streak · ${stats.savedWords} saved favorites',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapMd,
                    // 2x2 Key Metrics Grid
                    Row(
                      children: [
                        Expanded(
                          child: _DashboardMetricTile(
                            icon: Icons.school_rounded,
                            label: 'Words Learned',
                            value: '${stats.wordsLearned}',
                            accent: colors.primary,
                            background: colors.primaryContainer,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _DashboardMetricTile(
                            icon: Icons.quiz_rounded,
                            label: 'Quizzes Done',
                            value: '${stats.completedQuizzes}',
                            accent: colors.secondary,
                            background: colors.secondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Row(
                      children: [
                        Expanded(
                          child: _DashboardMetricTile(
                            icon: Icons.track_changes_rounded,
                            label: 'Quiz Accuracy',
                            value: '${stats.overallAccuracyPercent}%',
                            accent: custom.success,
                            background: custom.successContainer,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _DashboardMetricTile(
                            icon: Icons.bolt_rounded,
                            label: 'Active Today',
                            value: '$todayCount',
                            accent: custom.warning,
                            background: custom.warningContainer,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXl,
                    // 7-Day Daily Learning Activity Bar Chart
                    const SectionHeader(
                      title: 'Daily Learning Activity',
                      subtitle:
                          'தினசரி செயல்பாடு · Searches, learned words & quizzes',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: _WeeklyActivityChart(
                        points: weekPoints,
                        maxCount: maxActivity,
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Mastery by Proficiency Level
                    const SectionHeader(
                      title: 'Mastery by Level',
                      subtitle: 'Track Beginner, Intermediate & Advanced progress',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        children: VocabularyLevel.values.map((level) {
                          final levelWords = controller.entries
                              .where((e) => e.level == level)
                              .toList();
                          final learnedInLevel = levelWords
                              .where((e) => controller.isLearned(e.id))
                              .length;
                          final ratio = levelWords.isEmpty
                              ? 0.0
                              : learnedInLevel / levelWords.length;
                          final accent = switch (level) {
                            VocabularyLevel.beginner => custom.success,
                            VocabularyLevel.intermediate => custom.info,
                            VocabularyLevel.advanced => colors.primary,
                          };

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: level == VocabularyLevel.advanced
                                  ? 0
                                  : AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      level.label,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    AppSpacing.hGapXs,
                                    Text(
                                      level.labelTa,
                                      style: AppTypography.tamil(
                                        fontSize: 12,
                                        height: 1.35,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '$learnedInLevel / ${levelWords.length}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                AppSpacing.gapXxs,
                                ClipRRect(
                                  borderRadius: AppSpacing.borderPill,
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 7,
                                    backgroundColor:
                                        colors.surfaceContainerHigh,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Quiz Performance Summary
                    const SectionHeader(
                      title: 'Quiz Performance',
                      subtitle: 'Completed quizzes, answers & direction bests',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: stats.completedQuizzes == 0
                          ? Row(
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  color: colors.onSurfaceVariant,
                                ),
                                AppSpacing.hGapSm,
                                Expanded(
                                  child: Text(
                                    'No completed quizzes yet. Take a Quick Quiz in Practice to start tracking accuracy.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                _SummaryRow(
                                  label: 'Correct / Total Answers',
                                  value:
                                      '${stats.quizCorrectAnswers} / ${stats.quizTotalQuestions}',
                                ),
                                const Divider(),
                                _SummaryRow(
                                  label: 'Best தமிழ் → EN Score',
                                  value: '${controller.bestQuizScoreTaEn}',
                                ),
                                const Divider(),
                                _SummaryRow(
                                  label: 'Best EN → தமிழ் Score',
                                  value: '${controller.bestQuizScoreEnTa}',
                                ),
                              ],
                            ),
                    ),
                    AppSpacing.gapMd,
                    Row(
                      children: [
                        Expanded(
                          child: TransliaButton(
                            label: 'Learning History',
                            icon: Icons.history_rounded,
                            variant: TransliaButtonVariant.outlined,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LearningHistoryScreen(
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: TransliaButton(
                            label: 'Streaks & Badges',
                            icon: Icons.emoji_events_outlined,
                            variant: TransliaButtonVariant.secondary,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AchievementsScreen(
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapMd,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashboardMetricTile extends StatelessWidget {
  const _DashboardMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.background,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransliaCard(
      padding: AppSpacing.compactCardPadding,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart({
    required this.points,
    required this.maxCount,
  });

  final List<DailyActivityPoint> points;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const maxBarHeight = 104.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: points.map((point) {
        final barHeight = point.count == 0
            ? 8.0
            : math.max(16.0, (point.count / maxCount) * maxBarHeight);
        final barColor = point.isToday
            ? colors.primary
            : (point.count > 0
                ? colors.secondary.withValues(alpha: 0.72)
                : colors.surfaceContainerHigh);

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${point.count}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: point.isToday
                      ? colors.primary
                      : colors.onSurfaceVariant,
                  fontWeight:
                      point.isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              AppSpacing.gapXxs,
              SizedBox(
                height: maxBarHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 24,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: AppSpacing.borderXs,
                    ),
                  ),
                ),
              ),
              AppSpacing.gapXs,
              Text(
                point.isToday ? 'Today' : point.weekdayLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: point.isToday
                      ? colors.primary
                      : colors.onSurfaceVariant,
                  fontWeight:
                      point.isToday ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.tamil(
                fontSize: 13.5,
                height: 1.4,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
