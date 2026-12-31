import 'package:material_ui/material_ui.dart';

import '../models/quiz_result.dart';
import '../theme/theme.dart';
import '../widgets/language_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/translia_button.dart';
import '../widgets/translia_card.dart';

enum _AnswerFilter { all, correct, incorrect }

/// Dedicated quiz results screen presenting total score, correct/incorrect
/// answer counts, tiered bilingual performance feedback, filterable answer
/// review, and retake / done actions.
class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({
    super.key,
    required this.result,
    this.onRetake,
  });

  final QuizResult result;
  final VoidCallback? onRetake;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  _AnswerFilter _filter = _AnswerFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final result = widget.result;

    final visibleAnswers = switch (_filter) {
      _AnswerFilter.all => result.answers,
      _AnswerFilter.correct => result.correctAnswers,
      _AnswerFilter.incorrect => result.incorrectAnswers,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results · வினாடி வினா முடிவுகள்'),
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
                // Hero Score & Performance Card
                TransliaCard(
                  variant: TransliaCardVariant.gradient,
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        alignment: WrapAlignment.center,
                        children: [
                          LanguageBadge(
                            label: result.quizTitle,
                            isTamil: true,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            foregroundColor: Colors.white,
                          ),
                          if (result.isNewBestScore)
                            const LanguageBadge(
                              label: 'New Best!',
                              backgroundColor: AppColors.amberLight,
                              foregroundColor: AppColors.lightTextPrimary,
                            ),
                        ],
                      ),
                      AppSpacing.gapMd,
                      SizedBox(
                        width: 112,
                        height: 112,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: result.totalQuestions == 0
                                    ? 0
                                    : result.correctCount /
                                        result.totalQuestions,
                                strokeWidth: 9,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${result.accuracyPercent}%',
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${result.totalScore} / ${result.totalQuestions}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color:
                                        Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,
                      Text(
                        result.performanceTitle,
                        style: AppTypography.tamil(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.gapXxs,
                      Text(
                        result.performanceFeedback,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (result.bestScore > 0) ...[
                        AppSpacing.gapSm,
                        LanguageBadge(
                          label: 'Best Score: ${result.bestScore}',
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.gapMd,
                // Correct / Incorrect / Streak Breakdown
                Row(
                  children: [
                    Expanded(
                      child: _OutcomeMetricCard(
                        icon: Icons.check_circle_rounded,
                        label: 'Correct',
                        value: '${result.correctCount}',
                        accent: custom.success,
                        background: custom.successContainer,
                      ),
                    ),
                    AppSpacing.hGapSm,
                    Expanded(
                      child: _OutcomeMetricCard(
                        icon: Icons.cancel_rounded,
                        label: 'Incorrect',
                        value: '${result.incorrectCount}',
                        accent: colors.error,
                        background: colors.errorContainer,
                      ),
                    ),
                    AppSpacing.hGapSm,
                    Expanded(
                      child: _OutcomeMetricCard(
                        icon: Icons.local_fire_department_rounded,
                        label: 'Best Streak',
                        value: '${result.bestStreak}',
                        accent: custom.warning,
                        background: custom.warningContainer,
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapMd,
                // Performance Tip Card
                TransliaCard(
                  variant: TransliaCardVariant.filled,
                  padding: AppSpacing.compactCardPadding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 20,
                        color: custom.info,
                      ),
                      AppSpacing.hGapXs,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Performance Feedback',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: custom.info,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              result.performanceTip,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapXl,
                // Answer Review Section
                const SectionHeader(
                  title: 'Answer Review',
                  subtitle: 'Inspect your correct and incorrect answers',
                ),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ChoiceChip(
                      label: Text('All (${result.totalQuestions})'),
                      selected: _filter == _AnswerFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _AnswerFilter.all),
                    ),
                    ChoiceChip(
                      label: Text('Correct (${result.correctCount})'),
                      selected: _filter == _AnswerFilter.correct,
                      onSelected: (_) =>
                          setState(() => _filter = _AnswerFilter.correct),
                    ),
                    ChoiceChip(
                      label: Text('Incorrect (${result.incorrectCount})'),
                      selected: _filter == _AnswerFilter.incorrect,
                      onSelected: (_) =>
                          setState(() => _filter = _AnswerFilter.incorrect),
                    ),
                  ],
                ),
                AppSpacing.gapSm,
                if (visibleAnswers.isEmpty)
                  TransliaCard(
                    padding: AppSpacing.cardPadding,
                    child: Text(
                      _filter == _AnswerFilter.incorrect
                          ? 'No incorrect answers — perfect round!'
                          : 'No answers in this filter.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...visibleAnswers.map(
                    (record) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: _AnswerReviewCard(
                        record: record,
                        isEnglishToTamil: result.isEnglishToTamil,
                      ),
                    ),
                  ),
                AppSpacing.gapLg,
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TransliaButton(
                        label: 'Retake Quiz',
                        icon: Icons.replay_rounded,
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onRetake?.call();
                        },
                      ),
                    ),
                    AppSpacing.hGapSm,
                    TransliaButton(
                      label: 'Done',
                      variant: TransliaButtonVariant.outlined,
                      onPressed: () => Navigator.of(context).pop(),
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
  }
}

class _OutcomeMetricCard extends StatelessWidget {
  const _OutcomeMetricCard({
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          AppSpacing.gapXs,
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AnswerReviewCard extends StatelessWidget {
  const _AnswerReviewCard({
    required this.record,
    required this.isEnglishToTamil,
  });

  final QuizAnswerRecord record;
  final bool isEnglishToTamil;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    final entry = record.entry;
    final promptText = isEnglishToTamil ? entry.english : entry.tamil;
    final correctText = isEnglishToTamil ? entry.tamil : entry.english;
    final selectedText = isEnglishToTamil
        ? record.selectedOption.tamil
        : record.selectedOption.english;
    final meaningText = isEnglishToTamil ? entry.meaningTa : entry.meaningEn;

    final accent = record.isCorrect ? custom.success : colors.error;
    final bg = record.isCorrect
        ? custom.successContainer.withValues(alpha: 0.45)
        : colors.errorContainer.withValues(alpha: 0.45);

    return Container(
      padding: AppSpacing.compactCardPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderMd,
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            record.isCorrect
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            size: 20,
            color: accent,
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promptText,
                  style: isEnglishToTamil
                      ? theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        )
                      : AppTypography.tamil(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: colors.onSurface,
                        ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Correct answer: $correctText',
                  style: isEnglishToTamil
                      ? AppTypography.tamil(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: custom.success,
                        )
                      : theme.textTheme.bodySmall?.copyWith(
                          color: custom.success,
                          fontWeight: FontWeight.w700,
                        ),
                ),
                if (!record.isCorrect) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Your answer: $selectedText',
                    style: isEnglishToTamil
                        ? AppTypography.tamil(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                            color: colors.error,
                          )
                        : theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  meaningText,
                  style: isEnglishToTamil
                      ? AppTypography.tamil(
                          fontSize: 12,
                          height: 1.4,
                          color: colors.onSurfaceVariant,
                        )
                      : theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
