import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_button.dart';
import 'translia_card.dart';

/// Interactive Tamil-to-English multiple-choice quiz with four labeled options
/// (A–D), varied distractors, audio pronunciation, instant answer feedback,
/// streak tracking, progress bar, and a completion summary with restart.
class TamilEnglishQuiz extends StatefulWidget {
  const TamilEnglishQuiz({
    super.key,
    required this.entries,
    required this.allEntries,
    required this.pronunciationController,
    this.maxQuestions = 10,
    this.onWordAnswered,
  });

  /// Pool of target words to quiz (e.g., full catalog or saved bookmarks).
  final List<DictionaryEntry> entries;

  /// Complete dictionary catalog used to supply realistic distractors.
  final List<DictionaryEntry> allEntries;

  final PronunciationController pronunciationController;
  final int maxQuestions;
  final void Function(DictionaryEntry entry, bool isCorrect)? onWordAnswered;

  @override
  State<TamilEnglishQuiz> createState() => _TamilEnglishQuizState();
}

class _TamilEnglishQuizState extends State<TamilEnglishQuiz> {
  static const List<String> _optionLabels = <String>['A', 'B', 'C', 'D'];

  int _questionIndex = 0;
  int _roundSeed = 0;
  String? _selectedOptionId;
  int _score = 0;
  int _answered = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _completed = false;

  int get _totalQuestions => math.min(widget.entries.length, widget.maxQuestions);

  /// Generates 4 unique, varied options (1 target + 3 distractors) rotated
  /// deterministically using [_questionIndex] and [_roundSeed].
  List<DictionaryEntry> _buildOptions(
    DictionaryEntry target,
    int questionIndex,
  ) {
    final pool =
        widget.allEntries.where((entry) => entry.id != target.id).toList();
    final distractors = <DictionaryEntry>[];

    if (pool.isNotEmpty) {
      final start =
          ((questionIndex * 5) + (_roundSeed * 7)) % pool.length;
      final step = pool.length >= 7 ? 3 : 1;
      var cursor = start;
      var attempts = 0;
      while (distractors.length < 3 && attempts < pool.length) {
        final candidate = pool[cursor % pool.length];
        if (!distractors.any((d) => d.id == candidate.id)) {
          distractors.add(candidate);
        }
        cursor += step;
        attempts += 1;
      }
    }

    final options = <DictionaryEntry>[target, ...distractors];
    // Rotate option placement deterministically so the answer moves across A–D.
    final shift = (questionIndex + _roundSeed) % options.length;
    if (shift == 0) return options;
    return <DictionaryEntry>[
      ...options.sublist(shift),
      ...options.sublist(0, shift),
    ];
  }

  void _selectOption(DictionaryEntry chosen, DictionaryEntry target) {
    if (_selectedOptionId != null || _completed) return;
    final isCorrect = chosen.id == target.id;
    setState(() {
      _selectedOptionId = chosen.id;
      _answered += 1;
      if (isCorrect) {
        _score += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
    widget.onWordAnswered?.call(target, isCorrect);
  }

  void _nextQuestion() {
    widget.pronunciationController.stop();
    if (_questionIndex + 1 >= _totalQuestions) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _questionIndex += 1;
      _selectedOptionId = null;
    });
  }

  void _restartQuiz() {
    widget.pronunciationController.stop();
    setState(() {
      _roundSeed += 1;
      _questionIndex = 0;
      _selectedOptionId = null;
      _score = 0;
      _answered = 0;
      _streak = 0;
      _bestStreak = 0;
      _completed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    if (widget.entries.isEmpty) {
      return TransliaCard(
        padding: AppSpacing.cardPadding,
        child: Text(
          'No words available for quiz yet.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_completed) {
      final accuracy = _answered == 0
          ? 0
          : ((_score / _answered) * 100).round();
      final praise = accuracy >= 80
          ? 'Excellent work! · அருமை!'
          : accuracy >= 50
              ? 'Good progress! · நன்று!'
              : 'Keep practicing! · தொடர்ந்து பயிற்சி செய்யுங்கள்!';

      return TransliaCard(
        variant: TransliaCardVariant.elevated,
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: accuracy >= 50
                    ? custom.successContainer
                    : colors.primaryContainer,
                borderRadius: AppSpacing.borderXl,
              ),
              child: Icon(
                accuracy >= 50
                    ? Icons.emoji_events_rounded
                    : Icons.school_rounded,
                size: 36,
                color: accuracy >= 50 ? custom.success : colors.primary,
              ),
            ),
            AppSpacing.gapMd,
            Text(
              'Quiz Complete · வினாடி வினா முடிந்தது',
              style: AppTypography.tamil(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXxs,
            Text(
              praise,
              style: AppTypography.tamil(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapLg,
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Score',
                    value: '$_score / $_answered',
                    color: colors.primary,
                  ),
                ),
                AppSpacing.hGapXs,
                Expanded(
                  child: _SummaryMetric(
                    label: 'Accuracy',
                    value: '$accuracy%',
                    color: accuracy >= 50 ? custom.success : custom.warning,
                  ),
                ),
                AppSpacing.hGapXs,
                Expanded(
                  child: _SummaryMetric(
                    label: 'Best Streak',
                    value: '$_bestStreak',
                    color: colors.secondary,
                  ),
                ),
              ],
            ),
            AppSpacing.gapLg,
            TransliaButton(
              label: 'Restart Quiz',
              icon: Icons.replay_rounded,
              size: TransliaButtonSize.large,
              fullWidth: true,
              onPressed: _restartQuiz,
            ),
          ],
        ),
      );
    }

    final targetIndex =
        ((_questionIndex + (_roundSeed * 3)) % widget.entries.length);
    final target = widget.entries[targetIndex];
    final options = _buildOptions(target, _questionIndex);
    final isAnswered = _selectedOptionId != null;
    final isLastQuestion = _questionIndex + 1 >= _totalQuestions;
    final isCorrectSelection =
        isAnswered && _selectedOptionId == target.id;
    final progress = (_questionIndex + (isAnswered ? 1 : 0)) / _totalQuestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score, Streak & Question Counter
        Row(
          children: [
            LanguageBadge(label: 'Score: $_score / $_answered'),
            if (_streak >= 2) ...[
              AppSpacing.hGapXs,
              LanguageBadge(
                label: 'Streak: $_streak',
                backgroundColor: custom.warningContainer,
                foregroundColor: custom.warning,
              ),
            ],
            const Spacer(),
            Text(
              'Question ${_questionIndex + 1} of $_totalQuestions',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        AppSpacing.gapXs,
        ClipRRect(
          borderRadius: AppSpacing.borderPill,
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: colors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
          ),
        ),
        AppSpacing.gapMd,
        // Tamil Word Prompt Card
        TransliaCard(
          variant: TransliaCardVariant.filled,
          padding: AppSpacing.cardPadding,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        const LanguageBadge(label: 'தமிழ் → EN', isTamil: true),
                        LanguageBadge(
                          label: target.level.label,
                          backgroundColor: colors.surface,
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  PronunciationIconButton(
                    controller: widget.pronunciationController,
                    audioKey: 'quiz_ta_${target.id}',
                    text: target.tamil,
                    language: PronunciationLanguage.tamil,
                    size: 36,
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Text(
                'Choose the matching translation',
                style: theme.textTheme.labelMedium,
              ),
              AppSpacing.gapXs,
              Text(
                target.tamil,
                style: AppTypography.tamil(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1.38,
                  color: colors.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                target.pronunciation,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        AppSpacing.gapMd,
        // Four A–D Options
        ...options.asMap().entries.map((item) {
          final index = item.key;
          final option = item.value;
          final optionLetter =
              index < _optionLabels.length ? _optionLabels[index] : '';
          final isSelected = _selectedOptionId == option.id;
          final isCorrect = option.id == target.id;

          Color bg = colors.surface;
          Color border = custom.cardBorder;
          Color badgeBg = colors.surfaceContainerHigh;
          Color badgeFg = colors.onSurfaceVariant;

          if (isAnswered && isCorrect) {
            bg = custom.successContainer;
            border = custom.success;
            badgeBg = custom.success;
            badgeFg = Colors.white;
          } else if (isAnswered && isSelected && !isCorrect) {
            bg = colors.errorContainer;
            border = colors.error;
            badgeBg = colors.error;
            badgeFg = Colors.white;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: InkWell(
              onTap: isAnswered ? null : () => _selectOption(option, target),
              borderRadius: AppSpacing.borderMd,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: AppSpacing.compactCardPadding,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppSpacing.borderMd,
                  border: Border.all(
                    color: border,
                    width: isAnswered && (isCorrect || isSelected)
                        ? AppSpacing.borderFocus
                        : AppSpacing.borderThin,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: AppSpacing.borderXs,
                      ),
                      child: Text(
                        optionLetter,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: badgeFg,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AppSpacing.hGapSm,
                    Expanded(
                      child: Text(
                        option.english,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isAnswered && isCorrect)
                      Icon(
                        Icons.check_circle_rounded,
                        color: custom.success,
                      )
                    else if (isAnswered && isSelected && !isCorrect)
                      Icon(
                        Icons.cancel_rounded,
                        color: colors.error,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
        // Instant Answer Feedback Banner
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: isAnswered
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Container(
                    padding: AppSpacing.compactCardPadding,
                    decoration: BoxDecoration(
                      color: isCorrectSelection
                          ? custom.successContainer
                          : colors.errorContainer,
                      borderRadius: AppSpacing.borderMd,
                      border: Border.all(
                        color: isCorrectSelection
                            ? custom.success
                            : colors.error,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isCorrectSelection
                                  ? Icons.check_circle_rounded
                                  : Icons.info_rounded,
                              size: 20,
                              color: isCorrectSelection
                                  ? custom.success
                                  : colors.error,
                            ),
                            AppSpacing.hGapXs,
                            Expanded(
                              child: Text(
                                isCorrectSelection
                                    ? 'Correct! · சரியான பதில்!'
                                    : 'Not quite · தவறான பதில்',
                                style: AppTypography.tamil(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                  color: isCorrectSelection
                                      ? custom.success
                                      : colors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.gapXxs,
                        if (!isCorrectSelection) ...[
                          Text(
                            'Correct answer: ${target.english}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          target.meaningEn,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (isAnswered) ...[
          AppSpacing.gapMd,
          TransliaButton(
            label: isLastQuestion ? 'View Results' : 'Next Question',
            icon: isLastQuestion
                ? Icons.emoji_events_outlined
                : Icons.arrow_forward_rounded,
            size: TransliaButtonSize.large,
            fullWidth: true,
            onPressed: _nextQuestion,
          ),
        ],
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: AppSpacing.borderMd,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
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
