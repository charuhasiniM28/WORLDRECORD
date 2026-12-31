import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/learning_history_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

enum _PracticeMode { flashcards, quiz, fillBlanks, match, translate }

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
  // Default to Tamil word on front and English meaning on back.
  bool _tamilOnFront = true;
  QuizDirection _quizDirection = QuizDirection.tamilToEnglish;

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

  void _prevCard(int total) {
    _pronunciation.stop();
    setState(() {
      _cardIndex = (_cardIndex - 1 + total) % total;
      _revealed = false;
    });
  }

  void _nextCard(int total) {
    _pronunciation.stop();
    setState(() {
      _cardIndex = (_cardIndex + 1) % total;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allEntries = widget.controller.entries;
        final entries =
            widget.customEntries != null && widget.customEntries!.isNotEmpty
                ? widget.customEntries!
                : allEntries;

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
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Flashcards'),
                            selected: _mode == _PracticeMode.flashcards,
                            onSelected: (_) {
                              _pronunciation.stop();
                              setState(
                                () => _mode = _PracticeMode.flashcards,
                              );
                            },
                          ),
                          AppSpacing.hGapXs,
                          ChoiceChip(
                            label: const Text('Quick Quiz'),
                            selected: _mode == _PracticeMode.quiz,
                            onSelected: (_) {
                              _pronunciation.stop();
                              setState(() => _mode = _PracticeMode.quiz);
                            },
                          ),
                          AppSpacing.hGapXs,
                          ChoiceChip(
                            label: const Text('Fill Blanks'),
                            selected: _mode == _PracticeMode.fillBlanks,
                            onSelected: (_) {
                              _pronunciation.stop();
                              setState(
                                () => _mode = _PracticeMode.fillBlanks,
                              );
                            },
                          ),
                          AppSpacing.hGapXs,
                          ChoiceChip(
                            label: const Text('Match'),
                            selected: _mode == _PracticeMode.match,
                            onSelected: (_) {
                              _pronunciation.stop();
                              setState(() => _mode = _PracticeMode.match);
                            },
                          ),
                          AppSpacing.hGapXs,
                          ChoiceChip(
                            label: const Text('Translate'),
                            selected: _mode == _PracticeMode.translate,
                            onSelected: (_) {
                              _pronunciation.stop();
                              setState(() => _mode = _PracticeMode.translate);
                            },
                          ),
                        ],
                      ),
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
                              SizedBox(
                                width: double.infinity,
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    Text(
                                      'Card ${(_cardIndex % entries.length) + 1} of ${entries.length}',
                                      style: theme.textTheme.labelMedium,
                                    ),
                                    ActionChip(
                                      avatar: Icon(
                                        Icons.swap_horiz_rounded,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                      label: Text(
                                        _tamilOnFront
                                            ? 'தமிழ் → EN'
                                            : 'EN → தமிழ்',
                                        style: AppTypography.tamil(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.25,
                                          color: colors.onSurface,
                                        ),
                                      ),
                                      tooltip: 'Swap flashcard front language',
                                      onPressed: () {
                                        _pronunciation.stop();
                                        setState(() {
                                          _tamilOnFront = !_tamilOnFront;
                                          _revealed = false;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              AppSpacing.gapSm,
                              BilingualFlashcard(
                                entry: entry,
                                isFlipped: _revealed,
                                tamilOnFront: _tamilOnFront,
                                pronunciationController: _pronunciation,
                                onFlip: () =>
                                    setState(() => _revealed = !_revealed),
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
                              TransliaButton(
                                label: isLearned ? 'Learned' : 'Mark Learned',
                                icon: isLearned
                                    ? Icons.check_circle_rounded
                                    : Icons.school_outlined,
                                variant: TransliaButtonVariant.secondary,
                                fullWidth: true,
                                onPressed: () =>
                                    widget.controller.toggleLearned(entry.id),
                              ),
                              AppSpacing.gapSm,
                              Row(
                                children: [
                                  Expanded(
                                    child: TransliaButton(
                                      label: 'Previous',
                                      icon: Icons.arrow_back_rounded,
                                      variant: TransliaButtonVariant.outlined,
                                      onPressed: entries.length > 1
                                          ? () => _prevCard(entries.length)
                                          : null,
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
                    ] else if (_mode == _PracticeMode.quiz) ...[
                      Row(
                        children: [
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
                              selected:
                                  _quizDirection == QuizDirection.tamilToEnglish,
                              onSelected: (_) {
                                _pronunciation.stop();
                                setState(
                                  () => _quizDirection =
                                      QuizDirection.tamilToEnglish,
                                );
                              },
                            ),
                          ),
                          AppSpacing.hGapSm,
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
                              selected:
                                  _quizDirection == QuizDirection.englishToTamil,
                              onSelected: (_) {
                                _pronunciation.stop();
                                setState(
                                  () => _quizDirection =
                                      QuizDirection.englishToTamil,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapMd,
                      if (_quizDirection == QuizDirection.englishToTamil)
                        EnglishTamilQuiz(
                          entries: entries,
                          allEntries: allEntries,
                          pronunciationController: _pronunciation,
                          bestScore: widget.controller.bestQuizScoreEnTa,
                          onQuizCompleted: (score, total) => widget.controller
                              .recordQuizScore(
                            englishToTamil: true,
                            score: score,
                            totalQuestions: total,
                          ),
                        )
                      else
                        TamilEnglishQuiz(
                          entries: entries,
                          allEntries: allEntries,
                          pronunciationController: _pronunciation,
                          bestScore: widget.controller.bestQuizScoreTaEn,
                          onQuizCompleted: (score, total) => widget.controller
                              .recordQuizScore(
                            englishToTamil: false,
                            score: score,
                            totalQuestions: total,
                          ),
                        ),
                    ] else if (_mode == _PracticeMode.fillBlanks) ...[
                      FillInBlanksActivity(
                        pronunciationController: _pronunciation,
                      ),
                    ] else if (_mode == _PracticeMode.match) ...[
                      WordMatchingActivity(
                        entries: entries,
                        pronunciationController: _pronunciation,
                        onRoundCompleted: (matched, attempts) {
                          final accuracy = attempts == 0
                              ? 0
                              : ((matched / attempts) * 100).round();
                          widget.controller.recordCompletedActivity(
                            type: LearningActivityType.wordMatch,
                            title: 'Tamil ↔ English Match',
                            subtitle: 'Matched $matched pairs ($accuracy%)',
                            detail: '$attempts attempts',
                          );
                        },
                      ),
                    ] else ...[
                      SentenceTranslationActivity(
                        pronunciationController: _pronunciation,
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
