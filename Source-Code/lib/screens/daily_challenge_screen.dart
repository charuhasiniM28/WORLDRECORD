import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'word_detail_screen.dart';

/// Full Daily Vocabulary Challenge screen presenting today's 3 Tamil–English
/// words with pronunciations, meanings, bilingual example sentences, audio
/// playback, and live completion/streak tracking.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({
    super.key,
    required this.controller,
    this.pronunciationController,
  });

  final LearningController controller;
  final PronunciationController? pronunciationController;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  late final PronunciationController _pronunciation;
  late final bool _ownsPronunciation;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final challenge = widget.controller.dailyChallenge;
        final streak = widget.controller.challengeStreak;
        final isComplete = challenge.isComplete;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Challenge · தினசரி சவால்'),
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
                    // Hero Progress Card
                    TransliaCard(
                      variant: TransliaCardVariant.gradient,
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              LanguageBadge(
                                label: challenge.dateKey,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                              ),
                              LanguageBadge(
                                label: 'Streak: ${streak}d',
                                backgroundColor: streak > 0
                                    ? AppColors.amberLight
                                    : Colors.white.withValues(alpha: 0.2),
                                foregroundColor: streak > 0
                                    ? AppColors.lightTextPrimary
                                    : Colors.white,
                              ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          Text(
                            isComplete
                                ? 'Challenge Complete! · இன்றைய சவால் முடிந்தது!'
                                : 'Today’s 3 Vocabulary Words',
                            style: AppTypography.tamil(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              color: Colors.white,
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Text(
                            isComplete
                                ? 'Awesome consistency! Come back tomorrow for three fresh words.'
                                : 'Read each word, listen to its pronunciation, study the example sentence, and mark it complete.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          AppSpacing.gapMd,
                          ClipRRect(
                            borderRadius: AppSpacing.borderPill,
                            child: LinearProgressIndicator(
                              value: challenge.progress,
                              minHeight: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.24),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Text(
                            '${challenge.completedCount} of ${challenge.totalCount} words completed (${challenge.progressPercent}%)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,
                    const SectionHeader(
                      title: 'Challenge Words',
                      subtitle: 'New bilingual words with example sentences',
                    ),
                    AppSpacing.gapSm,
                    ...challenge.words.asMap().entries.map((item) {
                      final index = item.key;
                      final entry = item.value;
                      final isDone = challenge.isWordCompleted(entry.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _ChallengeWordCard(
                          index: index + 1,
                          total: challenge.totalCount,
                          entry: entry,
                          isDone: isDone,
                          pronunciation: _pronunciation,
                          onToggleComplete: () => widget.controller
                              .toggleDailyChallengeWord(entry.id),
                          onOpenDetails: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WordDetailScreen(
                                controller: widget.controller,
                                entry: entry,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (isComplete)
                      TransliaCard(
                        variant: TransliaCardVariant.filled,
                        padding: AppSpacing.compactCardPadding,
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: custom.success,
                              size: 24,
                            ),
                            AppSpacing.hGapSm,
                            Expanded(
                              child: Text(
                                'Logged to your Learning History and Progress Dashboard.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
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

class _ChallengeWordCard extends StatelessWidget {
  const _ChallengeWordCard({
    required this.index,
    required this.total,
    required this.entry,
    required this.isDone,
    required this.pronunciation,
    required this.onToggleComplete,
    required this.onOpenDetails,
  });

  final int index;
  final int total;
  final DictionaryEntry entry;
  final bool isDone;
  final PronunciationController pronunciation;
  final VoidCallback onToggleComplete;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return TransliaCard(
      variant:
          isDone ? TransliaCardVariant.filled : TransliaCardVariant.elevated,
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
                    LanguageBadge(
                      label: 'Word $index of $total',
                      backgroundColor: isDone
                          ? custom.successContainer
                          : colors.primaryContainer,
                      foregroundColor:
                          isDone ? custom.success : colors.primary,
                    ),
                    LanguageBadge(label: entry.level.label),
                    LanguageBadge(
                      label: entry.category,
                      backgroundColor: colors.surfaceContainerHigh,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              if (isDone)
                Icon(
                  Icons.check_circle_rounded,
                  color: custom.success,
                  size: 22,
                ),
            ],
          ),
          AppSpacing.gapSm,
          // English + audio
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.english,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (entry.pronunciationEn.isNotEmpty)
                      Text(
                        entry.pronunciationEn,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              PronunciationIconButton(
                controller: pronunciation,
                audioKey: 'dc_en_${entry.id}',
                text: entry.english,
                language: PronunciationLanguage.english,
                size: 36,
              ),
            ],
          ),
          AppSpacing.gapXs,
          // Tamil + audio
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.tamil,
                      style: AppTypography.tamil(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: colors.primary,
                      ),
                    ),
                    Text(
                      entry.pronunciation,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PronunciationIconButton(
                controller: pronunciation,
                audioKey: 'dc_ta_${entry.id}',
                text: entry.tamil,
                language: PronunciationLanguage.tamil,
                size: 36,
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(entry.meaningEn, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 2),
          Text(
            entry.meaningTa,
            style: AppTypography.tamil(
              fontSize: 13.5,
              height: 1.45,
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapSm,
          // Example sentence box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: AppSpacing.borderSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Example · எடுத்துக்காட்டு',
                  style: AppTypography.tamil(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: colors.primary,
                  ),
                ),
                AppSpacing.gapXxs,
                Text(
                  '“${entry.exampleEn}”',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '“${entry.exampleTa}”',
                  style: AppTypography.tamil(
                    fontSize: 13,
                    height: 1.45,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapSm,
          Row(
            children: [
              Expanded(
                child: TransliaButton(
                  label: isDone ? 'Completed' : 'Mark Complete',
                  icon: isDone
                      ? Icons.check_circle_rounded
                      : Icons.task_alt_rounded,
                  variant: isDone
                      ? TransliaButtonVariant.secondary
                      : TransliaButtonVariant.primary,
                  size: TransliaButtonSize.small,
                  onPressed: onToggleComplete,
                ),
              ),
              AppSpacing.hGapXs,
              TransliaButton(
                label: 'Details',
                variant: TransliaButtonVariant.outlined,
                size: TransliaButtonSize.small,
                onPressed: onOpenDetails,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
