import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'pronunciation_control.dart';
import 'translia_card.dart';

/// Interactive bilingual flashcard with a smooth 3D Y-axis flip animation.
/// By default (`tamilOnFront: true`), the front displays the Tamil word and
/// pronunciation, while the back reveals the English word, meaning, part of
/// speech, and bilingual example sentence.
class BilingualFlashcard extends StatefulWidget {
  const BilingualFlashcard({
    super.key,
    required this.entry,
    required this.isFlipped,
    required this.onFlip,
    required this.pronunciationController,
    this.tamilOnFront = true,
  });

  final DictionaryEntry entry;
  final bool isFlipped;
  final VoidCallback onFlip;
  final PronunciationController pronunciationController;
  final bool tamilOnFront;

  @override
  State<BilingualFlashcard> createState() => _BilingualFlashcardState();
}

class _BilingualFlashcardState extends State<BilingualFlashcard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: widget.isFlipped ? 1.0 : 0.0,
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant BilingualFlashcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.id != widget.entry.id ||
        oldWidget.tamilOnFront != widget.tamilOnFront) {
      // Jump cleanly when switching to a different word or swapping sides.
      _flipController.value = widget.isFlipped ? 1.0 : 0.0;
    } else if (oldWidget.isFlipped != widget.isFlipped) {
      if (widget.isFlipped) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.isFlipped
          ? 'Flashcard back showing meaning. Tap to flip back.'
          : 'Flashcard front. Tap to flip and reveal meaning.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onFlip,
        child: AnimatedBuilder(
          animation: _flipAnimation,
          builder: (context, _) {
            final angle = _flipAnimation.value * math.pi;
            final showBack = angle > (math.pi / 2);

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      // Counter-rotate so back text renders left-to-right.
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _BackFace(
                        entry: widget.entry,
                        pronunciation: widget.pronunciationController,
                        tamilOnFront: widget.tamilOnFront,
                      ),
                    )
                  : _FrontFace(
                      entry: widget.entry,
                      pronunciation: widget.pronunciationController,
                      tamilOnFront: widget.tamilOnFront,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({
    required this.entry,
    required this.pronunciation,
    required this.tamilOnFront,
  });

  final DictionaryEntry entry;
  final PronunciationController pronunciation;
  final bool tamilOnFront;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final word = tamilOnFront ? entry.tamil : entry.english;
    final phonetic = tamilOnFront ? entry.pronunciation : entry.pronunciationEn;
    final audioLang = tamilOnFront
        ? PronunciationLanguage.tamil
        : PronunciationLanguage.english;

    return TransliaCard(
      variant: TransliaCardVariant.gradient,
      padding: AppSpacing.cardPadding,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 280),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      LanguageBadge(
                        label: tamilOnFront ? 'தமிழ்' : 'EN',
                        isTamil: tamilOnFront,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        foregroundColor: Colors.white,
                      ),
                      LanguageBadge(
                        label: entry.category,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      LanguageBadge(
                        label: entry.level.label,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                    ],
                  ),
                ),
                PronunciationIconButton(
                  controller: pronunciation,
                  audioKey: 'fc_front_${entry.id}',
                  text: word,
                  language: audioLang,
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  size: 38,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Column(
                children: [
                  Text(
                    word,
                    style: tamilOnFront
                        ? AppTypography.tamil(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            height: 1.38,
                            color: Colors.white,
                          )
                        : theme.textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                          ),
                    textAlign: TextAlign.center,
                  ),
                  if (phonetic.isNotEmpty) ...[
                    AppSpacing.gapXs,
                    Text(
                      phonetic,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flip_rounded,
                  size: 16,
                  color: Colors.white.withValues(alpha: 0.84),
                ),
                AppSpacing.hGapXxs,
                Flexible(
                  child: Text(
                    tamilOnFront
                        ? 'Tap to flip for English meaning · திருப்புக'
                        : 'Tap to flip for Tamil meaning · திருப்புக',
                    style: AppTypography.tamil(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                      color: Colors.white.withValues(alpha: 0.86),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  const _BackFace({
    required this.entry,
    required this.pronunciation,
    required this.tamilOnFront,
  });

  final DictionaryEntry entry;
  final PronunciationController pronunciation;
  final bool tamilOnFront;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final answerWord = tamilOnFront ? entry.english : entry.tamil;
    final answerMeaning = tamilOnFront ? entry.meaningEn : entry.meaningTa;
    final answerPhonetic =
        tamilOnFront ? entry.pronunciationEn : entry.pronunciation;
    final answerLang = tamilOnFront
        ? PronunciationLanguage.english
        : PronunciationLanguage.tamil;
    final posLabel = tamilOnFront
        ? entry.partOfSpeech
        : (entry.partOfSpeechTa.isNotEmpty
            ? entry.partOfSpeechTa
            : entry.partOfSpeech);

    return TransliaCard(
      variant: TransliaCardVariant.elevated,
      padding: AppSpacing.cardPadding,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 280),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      LanguageBadge(
                        label: tamilOnFront
                            ? 'English Meaning'
                            : 'தமிழ் பொருள்',
                        isTamil: !tamilOnFront,
                      ),
                      if (posLabel.isNotEmpty)
                        LanguageBadge(
                          label: posLabel,
                          isTamil: !tamilOnFront,
                          backgroundColor: colors.surfaceContainerHigh,
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
                PronunciationIconButton(
                  controller: pronunciation,
                  audioKey: 'fc_back_${entry.id}',
                  text: answerWord,
                  language: answerLang,
                  size: 38,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                children: [
                  Text(
                    answerWord,
                    style: tamilOnFront
                        ? theme.textTheme.displaySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          )
                        : AppTypography.tamil(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: colors.primary,
                          ),
                    textAlign: TextAlign.center,
                  ),
                  if (answerPhonetic.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      answerPhonetic,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  AppSpacing.gapXs,
                  Text(
                    answerMeaning,
                    style: tamilOnFront
                        ? theme.textTheme.bodyMedium
                        : AppTypography.tamil(
                            fontSize: 14,
                            height: 1.5,
                            color: colors.onSurface,
                          ),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapSm,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: AppSpacing.borderSm,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Example · எடுத்துக்காட்டு',
                          style: AppTypography.tamil(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: colors.primary,
                          ),
                        ),
                        AppSpacing.gapXxs,
                        Text(
                          '“${entry.exampleEn}”',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '“${entry.exampleTa}”',
                          style: AppTypography.tamil(
                            fontSize: 12.5,
                            height: 1.45,
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flip_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                AppSpacing.hGapXxs,
                Text(
                  'Tap to flip back · திருப்புக',
                  style: AppTypography.tamil(
                    fontSize: 12,
                    height: 1.35,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
