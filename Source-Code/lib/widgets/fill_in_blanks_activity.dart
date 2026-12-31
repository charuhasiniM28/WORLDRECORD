import 'package:material_ui/material_ui.dart';

import '../models/fill_blank_item.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_button.dart';
import 'translia_card.dart';

enum _BlankDirection { englishToTamil, tamilToEnglish }

/// Interactive bilingual Fill-in-the-Blanks activity where learners see a full
/// reference sentence in one language and complete the missing word in the
/// translated sentence via word-bank chips or typed input.
class FillInBlanksActivity extends StatefulWidget {
  const FillInBlanksActivity({
    super.key,
    required this.pronunciationController,
    this.items = FillBlankItem.samples,
  });

  final PronunciationController pronunciationController;
  final List<FillBlankItem> items;

  @override
  State<FillInBlanksActivity> createState() => _FillInBlanksActivityState();
}

class _FillInBlanksActivityState extends State<FillInBlanksActivity> {
  final TextEditingController _inputController = TextEditingController();

  _BlankDirection _direction = _BlankDirection.englishToTamil;
  int _index = 0;
  int _score = 0;
  int _answered = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _showHint = false;
  String? _submittedAnswer;
  bool? _isCorrect;
  bool _completed = false;

  bool get _isEnglishToTamil => _direction == _BlankDirection.englishToTamil;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _switchDirection(_BlankDirection direction) {
    if (_direction == direction) return;
    widget.pronunciationController.stop();
    _inputController.clear();
    setState(() {
      _direction = direction;
      _index = 0;
      _score = 0;
      _answered = 0;
      _streak = 0;
      _bestStreak = 0;
      _showHint = false;
      _submittedAnswer = null;
      _isCorrect = null;
      _completed = false;
    });
  }

  void _checkAnswer(String rawAnswer, FillBlankItem item) {
    if (_submittedAnswer != null || _completed) return;
    final trimmed = rawAnswer.trim();
    if (trimmed.isEmpty) return;

    final expected =
        _isEnglishToTamil ? item.tamilAnswer : item.englishAnswer;
    final correct = trimmed.toLowerCase() == expected.toLowerCase();

    _inputController.text = trimmed;
    setState(() {
      _submittedAnswer = trimmed;
      _isCorrect = correct;
      _answered += 1;
      if (correct) {
        _score += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _nextItem() {
    widget.pronunciationController.stop();
    _inputController.clear();
    if (_index + 1 >= widget.items.length) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index += 1;
      _showHint = false;
      _submittedAnswer = null;
      _isCorrect = null;
    });
  }

  void _restart() {
    widget.pronunciationController.stop();
    _inputController.clear();
    setState(() {
      _index = 0;
      _score = 0;
      _answered = 0;
      _streak = 0;
      _bestStreak = 0;
      _showHint = false;
      _submittedAnswer = null;
      _isCorrect = null;
      _completed = false;
    });
  }

  String _formatSentence(String template, String? replacement) {
    if (replacement == null) return template;
    return template.replaceFirst('_____', replacement);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    if (widget.items.isEmpty) {
      return TransliaCard(
        padding: AppSpacing.cardPadding,
        child: Text(
          'No fill-in-the-blank sentences available yet.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_completed) {
      final accuracy =
          _answered == 0 ? 0 : ((_score / _answered) * 100).round();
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
                    : Icons.edit_note_rounded,
                size: 36,
                color: accuracy >= 50 ? custom.success : colors.primary,
              ),
            ),
            AppSpacing.gapMd,
            Text(
              'Activity Complete · பயிற்சி முடிந்தது',
              style: AppTypography.tamil(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXs,
            Text(
              'You completed $_score of $_answered translations correctly ($accuracy%).',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapMd,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.center,
              children: [
                LanguageBadge(label: 'Score: $_score / $_answered'),
                LanguageBadge(
                  label: 'Best Streak: $_bestStreak',
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.secondary,
                ),
              ],
            ),
            AppSpacing.gapLg,
            TransliaButton(
              label: 'Practice Again',
              icon: Icons.replay_rounded,
              size: TransliaButtonSize.large,
              fullWidth: true,
              onPressed: _restart,
            ),
          ],
        ),
      );
    }

    final item = widget.items[_index % widget.items.length];
    final isAnswered = _submittedAnswer != null;
    final correct = _isCorrect ?? false;
    final isLast = _index + 1 >= widget.items.length;

    final clueSentence =
        _isEnglishToTamil ? item.englishSentence : item.tamilSentence;
    final blankTemplate =
        _isEnglishToTamil ? item.tamilBlank : item.englishBlank;
    final expectedAnswer =
        _isEnglishToTamil ? item.tamilAnswer : item.englishAnswer;
    final fullTargetSentence =
        _isEnglishToTamil ? item.tamilSentence : item.englishSentence;
    final options =
        _isEnglishToTamil ? item.tamilOptions : item.englishOptions;
    final phonetic = _isEnglishToTamil
        ? item.tamilPronunciation
        : item.englishPronunciation;
    final audioLang = _isEnglishToTamil
        ? PronunciationLanguage.tamil
        : PronunciationLanguage.english;
    final progress = (_index + (isAnswered ? 1 : 0)) / widget.items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Direction toggle
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Center(
                  child: Text(
                    'EN → தமிழ்',
                    style: AppTypography.tamil(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                selected: _isEnglishToTamil,
                onSelected: (_) =>
                    _switchDirection(_BlankDirection.englishToTamil),
              ),
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: ChoiceChip(
                label: Center(
                  child: Text(
                    'தமிழ் → EN',
                    style: AppTypography.tamil(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                selected: !_isEnglishToTamil,
                onSelected: (_) =>
                    _switchDirection(_BlankDirection.tamilToEnglish),
              ),
            ),
          ],
        ),
        AppSpacing.gapMd,
        // Score & Progress
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            Wrap(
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
              ],
            ),
            Text(
              'Sentence ${_index + 1} of ${widget.items.length}',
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
        // Sentence Card
        TransliaCard(
          variant: TransliaCardVariant.filled,
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        LanguageBadge(label: item.context),
                        LanguageBadge(
                          label: _isEnglishToTamil
                              ? 'Complete in Tamil'
                              : 'Complete in English',
                          backgroundColor: colors.surface,
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  PronunciationIconButton(
                    controller: widget.pronunciationController,
                    audioKey: 'fb_${item.id}',
                    text: expectedAnswer,
                    language: audioLang,
                    size: 36,
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Text(
                _isEnglishToTamil ? 'English Clue' : 'தமிழ் குறிப்பு',
                style: AppTypography.tamil(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: colors.primary,
                ),
              ),
              AppSpacing.gapXxs,
              Text(
                '“$clueSentence”',
                style: _isEnglishToTamil
                    ? theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      )
                    : AppTypography.tamil(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        color: colors.onSurface,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1, color: custom.cardBorder),
              ),
              Text(
                'Fill in the blank · கோடிட்ட இடத்தை நிரப்புக',
                style: AppTypography.tamil(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                  color: colors.onSurfaceVariant,
                ),
              ),
              AppSpacing.gapXs,
              Text(
                _formatSentence(blankTemplate, _submittedAnswer),
                style: _isEnglishToTamil
                    ? AppTypography.tamil(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.55,
                        color: isAnswered
                            ? (correct ? custom.success : colors.error)
                            : colors.onSurface,
                      )
                    : theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                        color: isAnswered
                            ? (correct ? custom.success : colors.error)
                            : colors.onSurface,
                      ),
              ),
              if (_showHint) ...[
                AppSpacing.gapSm,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppSpacing.borderSm,
                  ),
                  child: Text(
                    'Hint: ${item.hint} ($phonetic)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: custom.info,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        AppSpacing.gapMd,
        // Word Bank Options
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(
              'Choose the missing word',
              style: theme.textTheme.labelMedium,
            ),
            if (!isAnswered)
              TextButton.icon(
                onPressed: () => setState(() => _showHint = !_showHint),
                icon: Icon(
                  _showHint
                      ? Icons.lightbulb_rounded
                      : Icons.lightbulb_outline_rounded,
                  size: 16,
                ),
                label: Text(_showHint ? 'Hide Hint' : 'Hint'),
              ),
          ],
        ),
        AppSpacing.gapXs,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: options.map((option) {
            final isSelected = _submittedAnswer?.toLowerCase() ==
                option.toLowerCase();
            final isCorrectOption =
                option.toLowerCase() == expectedAnswer.toLowerCase();

            Color? bg;
            Color? fg;
            Color borderColor = custom.cardBorder;
            if (isAnswered && isCorrectOption) {
              bg = custom.successContainer;
              fg = custom.success;
              borderColor = custom.success;
            } else if (isAnswered && isSelected && !isCorrectOption) {
              bg = colors.errorContainer;
              fg = colors.error;
              borderColor = colors.error;
            }

            return ActionChip(
              backgroundColor: bg,
              side: BorderSide(color: borderColor),
              label: Text(
                option,
                style: _isEnglishToTamil
                    ? AppTypography.tamil(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: fg ?? colors.onSurface,
                      )
                    : theme.textTheme.labelLarge?.copyWith(
                        color: fg ?? colors.onSurface,
                      ),
              ),
              onPressed: isAnswered ? null : () => _checkAnswer(option, item),
            );
          }).toList(),
        ),
        AppSpacing.gapMd,
        // Or type the answer directly
        if (!isAnswered)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (value) => _checkAnswer(value, item),
                  style: _isEnglishToTamil
                      ? AppTypography.tamil(
                          fontSize: 15,
                          height: 1.4,
                          color: colors.onSurface,
                        )
                      : theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: _isEnglishToTamil
                        ? 'Or type Tamil word...'
                        : 'Or type English word...',
                    prefixIcon: const Icon(Icons.edit_rounded),
                  ),
                ),
              ),
              AppSpacing.hGapXs,
              TransliaButton(
                label: 'Check',
                onPressed: () => _checkAnswer(_inputController.text, item),
              ),
            ],
          ),
        // Instant feedback banner
        if (isAnswered) ...[
          Container(
            padding: AppSpacing.compactCardPadding,
            decoration: BoxDecoration(
              color: correct ? custom.successContainer : colors.errorContainer,
              borderRadius: AppSpacing.borderMd,
              border: Border.all(
                color: correct ? custom.success : colors.error,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      correct
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      size: 20,
                      color: correct ? custom.success : colors.error,
                    ),
                    AppSpacing.hGapXs,
                    Expanded(
                      child: Text(
                        correct
                            ? 'Correct! · சரியான பதில்!'
                            : 'Not quite · தவறான பதில்',
                        style: AppTypography.tamil(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: correct ? custom.success : colors.error,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapXxs,
                if (!correct) ...[
                  Text(
                    'Missing word: $expectedAnswer',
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
                  fullTargetSentence,
                  style: _isEnglishToTamil
                      ? AppTypography.tamil(
                          fontSize: 13.5,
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
          AppSpacing.gapMd,
          TransliaButton(
            label: isLast ? 'View Results' : 'Next Sentence',
            icon: isLast
                ? Icons.emoji_events_outlined
                : Icons.arrow_forward_rounded,
            size: TransliaButtonSize.large,
            fullWidth: true,
            onPressed: _nextItem,
          ),
        ],
      ],
    );
  }
}
