import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

enum _PracticeMode { flashcards, quiz }

/// Interactive bilingual practice screen featuring flip flashcards and a
/// multiple-choice quick quiz backed by Translia's dictionary entries.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.controller,
    this.pronunciationController,
    this.customEntries,
    this.title,
  });

  final LearningController controller;
  final PronunciationController? pronunciationController;
  final List<DictionaryEntry>? customEntries;
  final String? title;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final PronunciationController _pronunciation;
  late final bool _ownsPronunciation;
  _PracticeMode _mode = _PracticeMode.flashcards;
  int _cardIndex = 0;
  bool _revealed = false;

  int _quizIndex = 0;
  String? _selectedOptionId;
  int _quizScore = 0;
  int _quizAnswered = 0;

  @override
  void initState() {
    super.initState();
    _ownsPronunciation = widget.pronunciationController == null;
    _pronunciation =
        widget.pronunciationController ?? PronunciationController();
  }

  @override
  void dispose() {
    if (_ownsPronunciation) {
      _pronunciation.dispose();
    }
    super.dispose();
  }

  List<DictionaryEntry> _quizOptions(
    List<DictionaryEntry> allEntries,
    DictionaryEntry target,
  ) {
    final distractors =
        allEntries.where((e) => e.id != target.id).take(3).toList();
    final options = <DictionaryEntry>[target, ...distractors];
    options.sort((a, b) => a.id.compareTo(b.id));
    return options;
  }

  void _nextCard(int total) {
    _pronunciation.stop();
    setState(() {
      _cardIndex = (_cardIndex + 1) % total;
      _revealed = false;
    });
  }

  void _nextQuiz(int total) {
    setState(() {
      _quizIndex = (_quizIndex + 1) % total;
      _selectedOptionId = null;
    });
  }

  void _selectAnswer(DictionaryEntry chosen, DictionaryEntry target) {
    if (_selectedOptionId != null) return;
    setState(() {
      _selectedOptionId = chosen.id;
      _quizAnswered += 1;
      if (chosen.id == target.id) {
        _quizScore += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allEntries = widget.controller.entries;
        final entries =
            widget.customEntries != null && widget.customEntries!.isNotEmpty
                ? widget.customEntries!
                : allEntries;
        final direction = widget.controller.direction;
        final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;

        return Scaffold(
          appBar: AppBar(title: Text(widget.title ?? 'Practice · பயிற்சி')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Flashcards')),
                            selected: _mode == _PracticeMode.flashcards,
                            onSelected: (_) => setState(
                              () => _mode = _PracticeMode.flashcards,
                            ),
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Quick Quiz')),
                            selected: _mode == _PracticeMode.quiz,
                            onSelected: (_) => setState(
                              () => _mode = _PracticeMode.quiz,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXl,
                    if (_mode == _PracticeMode.flashcards) ...[
                      Builder(
                        builder: (context) {
                          final entry = entries[_cardIndex % entries.length];
                          final isLearned =
                              widget.controller.isLearned(entry.id);
                          return Column(
                            children: [
                              Text(
                                'Card ${(_cardIndex % entries.length) + 1} of ${entries.length}',
                                style: theme.textTheme.labelMedium,
                              ),
                              AppSpacing.gapSm,
                              TransliaCard(
                                variant: TransliaCardVariant.gradient,
                                onTap: () =>
                                    setState(() => _revealed = !_revealed),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Column(
                                    children: [
                                      LanguageBadge(
                                        label: entry.category,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.2),
                                        foregroundColor: Colors.white,
                                      ),
                                      AppSpacing.gapLg,
                                      Text(
                                        isTamilPrimary
                                            ? entry.tamil
                                            : entry.english,
                                        style: isTamilPrimary
                                            ? AppTypography.tamil(
                                                fontSize: 34,
                                                fontWeight: FontWeight.w700,
                                                height: 1.35,
                                                color: Colors.white,
                                              )
                                            : theme.textTheme.displayMedium
                                                ?.copyWith(color: Colors.white),
                                        textAlign: TextAlign.center,
                                      ),
                                      AppSpacing.gapXs,
                                      Text(
                                        entry.pronunciation,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                      AppSpacing.gapSm,
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          PronunciationIconButton(
                                            controller: _pronunciation,
                                            audioKey: 'card_en_${entry.id}',
                                            text: entry.english,
                                            language:
                                                PronunciationLanguage.english,
                                            foregroundColor: Colors.white,
                                            backgroundColor: Colors.white
                                                .withValues(alpha: 0.2),
                                            size: 38,
                                          ),
                                          AppSpacing.hGapXs,
                                          PronunciationIconButton(
                                            controller: _pronunciation,
                                            audioKey: 'card_ta_${entry.id}',
                                            text: entry.tamil,
                                            language:
                                                PronunciationLanguage.tamil,
                                            foregroundColor: Colors.white,
                                            backgroundColor: Colors.white
                                                .withValues(alpha: 0.2),
                                            size: 38,
                                          ),
                                        ],
                                      ),
                                      AppSpacing.gapMd,
                                      if (_revealed) ...[
                                        Divider(
                                          color: Colors.white
                                              .withValues(alpha: 0.28),
                                        ),
                                        AppSpacing.gapMd,
                                        Text(
                                          isTamilPrimary
                                              ? entry.english
                                              : entry.tamil,
                                          style: isTamilPrimary
                                              ? theme.textTheme.headlineMedium
                                                  ?.copyWith(
                                                  color: Colors.white,
                                                )
                                              : AppTypography.tamil(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.35,
                                                  color: Colors.white,
                                                ),
                                        ),
                                        AppSpacing.gapXs,
                                        Text(
                                          isTamilPrimary
                                              ? entry.meaningEn
                                              : entry.meaningTa,
                                          style: isTamilPrimary
                                              ? theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.9),
                                                )
                                              : AppTypography.tamil(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.5,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.9),
                                                ),
                                          textAlign: TextAlign.center,
                                        ),
                                        AppSpacing.gapMd,
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(
                                            AppSpacing.sm,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.14),
                                            borderRadius: AppSpacing.borderSm,
                                          ),
                                          child: Column(
                                            children: [
                                              Text(
                                                'Example · எடுத்துக்காட்டு',
                                                style: AppTypography.tamil(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.35,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                ),
                                              ),
                                              AppSpacing.gapXxs,
                                              Text(
                                                '“${entry.exampleEn}”',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.96),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '“${entry.exampleTa}”',
                                                style: AppTypography.tamil(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.45,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.9),
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ] else
                                        Text(
                                          'Tap card to reveal meaning · பொருள் காண்க',
                                          style: AppTypography.tamil(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            height: 1.4,
                                            color: Colors.white
                                                .withValues(alpha: 0.82),
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              AppSpacing.gapLg,
                              TransliaButton(
                                label: _revealed
                                    ? 'Hide Meaning'
                                    : 'Reveal Meaning',
                                icon: _revealed
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                variant: TransliaButtonVariant.outlined,
                                fullWidth: true,
                                onPressed: () =>
                                    setState(() => _revealed = !_revealed),
                              ),
                              AppSpacing.gapSm,
                              Row(
                                children: [
                                  Expanded(
                                    child: TransliaButton(
                                      label: isLearned
                                          ? 'Learned'
                                          : 'Mark Learned',
                                      icon: isLearned
                                          ? Icons.check_circle_rounded
                                          : Icons.school_outlined,
                                      variant: TransliaButtonVariant.secondary,
                                      onPressed: () => widget.controller
                                          .toggleLearned(entry.id),
                                    ),
                                  ),
                                  AppSpacing.hGapSm,
                                  Expanded(
                                    child: TransliaButton(
                                      label: 'Next Card',
                                      icon: Icons.arrow_forward_rounded,
                                      onPressed: () => _nextCard(entries.length),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ] else ...[
                      Builder(
                        builder: (context) {
                          final target = entries[_quizIndex % entries.length];
                          final options = _quizOptions(allEntries, target);
                          final answered = _selectedOptionId != null;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  LanguageBadge(
                                    label: 'Score: $_quizScore / $_quizAnswered',
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Question ${(_quizIndex % entries.length) + 1}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ],
                              ),
                              AppSpacing.gapMd,
                              TransliaCard(
                                variant: TransliaCardVariant.filled,
                                child: Column(
                                  children: [
                                    Text(
                                      'Choose the matching translation',
                                      style: theme.textTheme.labelMedium,
                                    ),
                                    AppSpacing.gapSm,
                                    Text(
                                      isTamilPrimary
                                          ? target.tamil
                                          : target.english,
                                      style: isTamilPrimary
                                          ? AppTypography.tamil(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w700,
                                              height: 1.35,
                                              color: colors.onSurface,
                                            )
                                          : theme.textTheme.displaySmall,
                                    ),
                                  ],
                                ),
                              ),
                              AppSpacing.gapMd,
                              ...options.map((option) {
                                final isSelected =
                                    _selectedOptionId == option.id;
                                final isCorrect = option.id == target.id;

                                Color? bg;
                                Color border = custom.cardBorder;
                                if (answered && isCorrect) {
                                  bg = custom.successContainer;
                                  border = custom.success;
                                } else if (answered &&
                                    isSelected &&
                                    !isCorrect) {
                                  bg = colors.errorContainer;
                                  border = colors.error;
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: InkWell(
                                    onTap: () => _selectAnswer(option, target),
                                    borderRadius: AppSpacing.borderMd,
                                    child: Container(
                                      padding: AppSpacing.compactCardPadding,
                                      decoration: BoxDecoration(
                                        color: bg ?? colors.surface,
                                        borderRadius: AppSpacing.borderMd,
                                        border: Border.all(
                                          color: border,
                                          width: answered &&
                                                  (isCorrect || isSelected)
                                              ? AppSpacing.borderFocus
                                              : AppSpacing.borderThin,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              isTamilPrimary
                                                  ? option.english
                                                  : option.tamil,
                                              style: isTamilPrimary
                                                  ? theme.textTheme.titleSmall
                                                  : AppTypography.tamil(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      height: 1.35,
                                                      color: colors.onSurface,
                                                    ),
                                            ),
                                          ),
                                          if (answered && isCorrect)
                                            Icon(
                                              Icons.check_circle_rounded,
                                              color: custom.success,
                                            )
                                          else if (answered &&
                                              isSelected &&
                                              !isCorrect)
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
                              if (answered) ...[
                                AppSpacing.gapSm,
                                TransliaButton(
                                  label: 'Next Question',
                                  icon: Icons.arrow_forward_rounded,
                                  size: TransliaButtonSize.large,
                                  fullWidth: true,
                                  onPressed: () => _nextQuiz(entries.length),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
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
