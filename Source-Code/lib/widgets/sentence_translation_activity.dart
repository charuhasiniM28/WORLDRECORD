import 'package:material_ui/material_ui.dart';

import '../models/sentence_translation_item.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_button.dart';
import 'translia_card.dart';

/// Interactive sentence translation practice where learners read a simple
/// Tamil sentence, translate it into English (by typing or tapping word-bank
/// chips), and receive instant exact/partial/retry answer feedback.
class SentenceTranslationActivity extends StatefulWidget {
  const SentenceTranslationActivity({
    super.key,
    required this.pronunciationController,
    this.items = SentenceTranslationItem.samples,
  });

  final PronunciationController pronunciationController;
  final List<SentenceTranslationItem> items;

  @override
  State<SentenceTranslationActivity> createState() =>
      _SentenceTranslationActivityState();
}

class _SentenceTranslationActivityState
    extends State<SentenceTranslationActivity> {
  final TextEditingController _inputController = TextEditingController();

  int _index = 0;
  bool _showPronunciation = false;
  TranslationFeedback? _feedback;
  int _exactCount = 0;
  int _attemptedCount = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _completed = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _appendWord(String word) {
    if (_feedback != null) return;
    final current = _inputController.text.trim();
    final updated = current.isEmpty ? word : '$current $word';
    _inputController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
    setState(() {});
  }

  void _checkTranslation(SentenceTranslationItem item) {
    final answer = _inputController.text.trim();
    if (answer.isEmpty) return;

    final result = item.evaluate(answer);
    setState(() {
      _feedback = result;
      _attemptedCount += 1;
      if (result.isExact) {
        _exactCount += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _tryAgain() {
    setState(() {
      _feedback = null;
    });
  }

  void _nextSentence() {
    widget.pronunciationController.stop();
    _inputController.clear();
    if (_index + 1 >= widget.items.length) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index += 1;
      _showPronunciation = false;
      _feedback = null;
    });
  }

  void _restart() {
    widget.pronunciationController.stop();
    _inputController.clear();
    setState(() {
      _index = 0;
      _showPronunciation = false;
      _feedback = null;
      _exactCount = 0;
      _attemptedCount = 0;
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

    if (widget.items.isEmpty) {
      return TransliaCard(
        padding: AppSpacing.cardPadding,
        child: Text(
          'No translation sentences available yet.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_completed) {
      final accuracy = _attemptedCount == 0
          ? 0
          : ((_exactCount / _attemptedCount) * 100).round();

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
                    : Icons.translate_rounded,
                size: 36,
                color: accuracy >= 50 ? custom.success : colors.primary,
              ),
            ),
            AppSpacing.gapMd,
            Text(
              'Practice Complete · பயிற்சி முடிந்தது',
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
              'You nailed $_exactCount exact translations across $_attemptedCount attempts ($accuracy%).',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapMd,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.center,
              children: [
                LanguageBadge(label: 'Exact: $_exactCount'),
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
    final feedback = _feedback;
    final hasFeedback = feedback != null;
    final isLast = _index + 1 >= widget.items.length;
    final progress = (_index + (hasFeedback ? 1 : 0)) / widget.items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Stats & Progress
        Row(
          children: [
            Flexible(
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  LanguageBadge(label: 'Exact: $_exactCount'),
                  if (_streak >= 2)
                    LanguageBadge(
                      label: 'Streak: $_streak',
                      backgroundColor: custom.warningContainer,
                      foregroundColor: custom.warning,
                    ),
                ],
              ),
            ),
            AppSpacing.hGapXs,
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
        // Tamil Prompt Card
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
                        const LanguageBadge(
                          label: 'தமிழ் → English',
                          isTamil: true,
                        ),
                        LanguageBadge(
                          label: item.context,
                          backgroundColor: colors.surface,
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  PronunciationIconButton(
                    controller: widget.pronunciationController,
                    audioKey: 'st_ta_${item.id}',
                    text: item.tamil,
                    language: PronunciationLanguage.tamil,
                    size: 36,
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Text(
                'Translate this Tamil sentence into English',
                style: theme.textTheme.labelMedium,
              ),
              AppSpacing.gapXs,
              Text(
                item.tamil,
                style: AppTypography.tamil(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  color: colors.onSurface,
                ),
              ),
              if (_showPronunciation) ...[
                AppSpacing.gapXs,
                Text(
                  item.pronunciation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              AppSpacing.gapXs,
              TextButton.icon(
                onPressed: () => setState(
                  () => _showPronunciation = !_showPronunciation,
                ),
                icon: Icon(
                  _showPronunciation
                      ? Icons.visibility_off_outlined
                      : Icons.record_voice_over_outlined,
                  size: 16,
                ),
                label: Text(
                  _showPronunciation
                      ? 'Hide Pronunciation'
                      : 'Show Pronunciation',
                ),
              ),
            ],
          ),
        ),
        AppSpacing.gapMd,
        // Quick Word Bank
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(
              'Tap words or type your translation',
              style: theme.textTheme.labelMedium,
            ),
            if (_inputController.text.isNotEmpty && !hasFeedback)
              TextButton(
                onPressed: () {
                  _inputController.clear();
                  setState(() {});
                },
                child: const Text('Clear'),
              ),
          ],
        ),
        AppSpacing.gapXs,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: item.wordBank
              .map(
                (word) => ActionChip(
                  label: Text(word),
                  onPressed: hasFeedback ? null : () => _appendWord(word),
                ),
              )
              .toList(),
        ),
        AppSpacing.gapSm,
        // Translation input field
        TextField(
          controller: _inputController,
          enabled: !hasFeedback,
          minLines: 2,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _checkTranslation(item),
          decoration: const InputDecoration(
            hintText: 'Write the English translation here...',
            prefixIcon: Icon(Icons.translate_rounded),
          ),
        ),
        AppSpacing.gapSm,
        if (!hasFeedback)
          TransliaButton(
            label: 'Check Translation',
            icon: Icons.check_rounded,
            size: TransliaButtonSize.large,
            fullWidth: true,
            onPressed: _inputController.text.trim().isEmpty
                ? null
                : () => _checkTranslation(item),
          ),
        // Feedback Banner
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: hasFeedback
              ? _FeedbackCard(
                  feedback: feedback,
                  item: item,
                  pronunciationController: widget.pronunciationController,
                )
              : const SizedBox.shrink(),
        ),
        if (hasFeedback) ...[
          AppSpacing.gapMd,
          Row(
            children: [
              if (!feedback.isExact) ...[
                Expanded(
                  child: TransliaButton(
                    label: 'Try Again',
                    icon: Icons.edit_rounded,
                    variant: TransliaButtonVariant.outlined,
                    onPressed: _tryAgain,
                  ),
                ),
                AppSpacing.hGapSm,
              ],
              Expanded(
                child: TransliaButton(
                  label: isLast ? 'View Summary' : 'Next Sentence',
                  icon: isLast
                      ? Icons.emoji_events_outlined
                      : Icons.arrow_forward_rounded,
                  onPressed: _nextSentence,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.feedback,
    required this.item,
    required this.pronunciationController,
  });

  final TranslationFeedback feedback;
  final SentenceTranslationItem item;
  final PronunciationController pronunciationController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    final (Color bg, Color accent, IconData icon, String heading) =
        switch (feedback.grade) {
      TranslationGrade.exact => (
          custom.successContainer,
          custom.success,
          Icons.check_circle_rounded,
          'Great translation! · சரியான மொழிபெயர்ப்பு!',
        ),
      TranslationGrade.close => (
          custom.warningContainer,
          custom.warning,
          Icons.tips_and_updates_rounded,
          'Almost there! · மிக அருகில்!',
        ),
      TranslationGrade.needsWork => (
          colors.errorContainer,
          colors.error,
          Icons.info_rounded,
          'Keep trying! · மீண்டும் கவனியுங்கள்',
        ),
    };

    return Container(
      padding: AppSpacing.compactCardPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderMd,
        border: Border.all(color: accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: accent),
              AppSpacing.hGapXs,
              Expanded(
                child: Text(
                  heading,
                  style: AppTypography.tamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: accent,
                  ),
                ),
              ),
              PronunciationIconButton(
                controller: pronunciationController,
                audioKey: 'st_en_${item.id}',
                text: item.referenceEnglish,
                language: PronunciationLanguage.english,
                size: 34,
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            'Reference translation:',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.referenceEnglish,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          if (feedback.missingKeywords.isNotEmpty) ...[
            AppSpacing.gapXs,
            Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Key words to include: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ...feedback.missingKeywords.map(
                  (kw) => LanguageBadge(
                    label: kw,
                    backgroundColor: colors.surface,
                    foregroundColor: accent,
                  ),
                ),
              ],
            ),
          ],
          AppSpacing.gapXs,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              AppSpacing.hGapXxs,
              Expanded(
                child: Text(
                  item.grammarNote,
                  style: AppTypography.tamil(
                    fontSize: 12,
                    height: 1.45,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
