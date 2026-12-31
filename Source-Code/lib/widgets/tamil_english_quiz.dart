import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/quiz_result.dart';
import '../screens/quiz_result_screen.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_button.dart';
import 'translia_card.dart';

/// Direction for Translia's bilingual multiple-choice translation quizzes.
enum QuizDirection {
  tamilToEnglish,
  englishToTamil,
}

/// Interactive bilingual multiple-choice quiz with four labeled options (A–D),
/// varied distractors, audio pronunciation, instant answer feedback, score &
/// streak tracking, optional persisted best score, and a completion summary.
class TamilEnglishQuiz extends StatefulWidget {
  const TamilEnglishQuiz({
    super.key,
    required this.entries,
    required this.allEntries,
    required this.pronunciationController,
    this.direction = QuizDirection.tamilToEnglish,
    this.maxQuestions = 10,
    this.bestScore = 0,
    this.onWordAnswered,
    this.onQuizCompleted,
  });

  /// Pool of target words to quiz (e.g., full catalog or saved bookmarks).
  final List<DictionaryEntry> entries;

  /// Complete dictionary catalog used to supply realistic distractors.
  final List<DictionaryEntry> allEntries;

  final PronunciationController pronunciationController;
  final QuizDirection direction;
  final int maxQuestions;
  final int bestScore;
  final void Function(DictionaryEntry entry, bool isCorrect)? onWordAnswered;
  final void Function(int score, int total)? onQuizCompleted;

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
  final List<QuizAnswerRecord> _answerHistory = <QuizAnswerRecord>[];

  bool get _isEnglishToTamil => widget.direction == QuizDirection.englishToTamil;

  int get _totalQuestions => math.min(widget.entries.length, widget.maxQuestions);

  @override
  void didUpdateWidget(covariant TamilEnglishQuiz oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.direction != widget.direction) {
      _questionIndex = 0;
      _roundSeed = 0;
      _selectedOptionId = null;
      _score = 0;
      _answered = 0;
      _streak = 0;
      _bestStreak = 0;
      _completed = false;
      _answerHistory.clear();
    }
  }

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
      final start = ((questionIndex * 5) + (_roundSeed * 7)) % pool.length;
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
      _answerHistory.add(
        QuizAnswerRecord(
          entry: target,
          selectedOption: chosen,
          isCorrect: isCorrect,
        ),
      );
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
      widget.onQuizCompleted?.call(_score, _answered);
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
      _answerHistory.clear();
    });
  }

  void _openDetailedResults() {
    final quizResult = QuizResult(
      quizTitle: _isEnglishToTamil ? 'EN → தமிழ் Quiz' : 'தமிழ் → EN Quiz',
      isEnglishToTamil: _isEnglishToTamil,
      answers: List<QuizAnswerRecord>.from(_answerHistory),
      bestStreak: _bestStreak,
      previousBestScore: widget.bestScore,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          result: quizResult,
          onRetake: _restartQuiz,
        ),
      ),
    );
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
      final accuracy =
          _answered == 0 ? 0 : ((_score / _answered) * 100).round();
      final praise = accuracy >= 80
          ? 'Excellent work! · அருமை!'
          : accuracy >= 50
              ? 'Good progress! · நன்று!'
              : 'Keep practicing! · தொடர்ந்து பயிற்சி செய்யுங்கள்!';
      final best = math.max(widget.bestScore, _score);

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
            if (best > 0) ...[
              AppSpacing.gapSm,
              Text(
                'Best Score: $best',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
            AppSpacing.gapLg,
            TransliaButton(
              label: 'View Detailed Results',
              icon: Icons.assessment_outlined,
              size: TransliaButtonSize.large,
              fullWidth: true,
              onPressed: _openDetailedResults,
            ),
            AppSpacing.gapSm,
            TransliaButton(
              label: 'Restart Quiz',
              icon: Icons.replay_rounded,
              variant: TransliaButtonVariant.outlined,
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
    final isCorrectSelection = isAnswered && _selectedOptionId == target.id;
    final progress = (_questionIndex + (isAnswered ? 1 : 0)) / _totalQuestions;

    final promptWord = _isEnglishToTamil ? target.english : target.tamil;
    final promptPhonetic =
        _isEnglishToTamil ? target.pronunciationEn : target.pronunciation;
    final promptAudioLang = _isEnglishToTamil
        ? PronunciationLanguage.english
        : PronunciationLanguage.tamil;
    final answerText = _isEnglishToTamil ? target.tamil : target.english;
    final answerMeaning =
        _isEnglishToTamil ? target.meaningTa : target.meaningEn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score, Streak, Best & Question Counter
        Row(
          children: [
            Flexible(
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  LanguageBadge(label: 'Score: $_score / $_answered'),
                  if (_streak >= 2)
                    LanguageBadge(
                      label: 'Streak: $_streak',
                      backgroundColor: custom.warningContainer,
                      foregroundColor: custom.warning,
                    ),
                  if (widget.bestScore > 0)
                    LanguageBadge(
                      label: 'Best: ${widget.bestScore}',
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.secondary,
                    ),
                ],
              ),
            ),
            AppSpacing.hGapXs,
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
        // Prompt Word Card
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
                        LanguageBadge(
                          label: _isEnglishToTamil ? 'EN → தமிழ்' : 'தமிழ் → EN',
                          isTamil: true,
                        ),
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
                    audioKey:
                        'quiz_${_isEnglishToTamil ? 'en' : 'ta'}_${target.id}',
                    text: promptWord,
                    language: promptAudioLang,
                    size: 36,
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Text(
                _isEnglishToTamil
                    ? 'Choose the Tamil translation'
                    : 'Choose the matching translation',
                style: theme.textTheme.labelMedium,
              ),
              AppSpacing.gapXs,
              Text(
                promptWord,
                style: _isEnglishToTamil
                    ? theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      )
                    : AppTypography.tamil(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.38,
                        color: colors.onSurface,
                      ),
                textAlign: TextAlign.center,
              ),
              if (promptPhonetic.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  promptPhonetic,
                  style: theme.textTheme.bodySmall,
                ),
              ],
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
          final optionText = _isEnglishToTamil ? option.tamil : option.english;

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
                        optionText,
                        style: _isEnglishToTamil
                            ? AppTypography.tamil(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                                color: colors.onSurface,
                              )
                            : theme.textTheme.titleSmall?.copyWith(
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
                            'Correct answer: $answerText',
                            style: _isEnglishToTamil
                                ? AppTypography.tamil(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                    color: colors.onSurface,
                                  )
                                : theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          answerMeaning,
                          style: _isEnglishToTamil
                              ? AppTypography.tamil(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: colors.onSurface,
                                )
                              : theme.textTheme.bodySmall?.copyWith(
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
