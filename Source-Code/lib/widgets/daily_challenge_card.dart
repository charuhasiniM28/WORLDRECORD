import 'package:material_ui/material_ui.dart';

import '../models/daily_challenge.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'translia_button.dart';
import 'translia_card.dart';

/// Compact home dashboard card previewing today's 3-word Tamil–English
/// vocabulary challenge with live completion progress and streak badge.
class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({
    super.key,
    required this.challenge,
    required this.streak,
    required this.onOpenChallenge,
  });

  final DailyChallenge challenge;
  final int streak;
  final VoidCallback onOpenChallenge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final isComplete = challenge.isComplete;

    final buttonLabel = isComplete
        ? 'Review Challenge'
        : (challenge.completedCount > 0 ? 'Continue' : 'Start Challenge');

    return TransliaCard(
      variant: TransliaCardVariant.elevated,
      padding: AppSpacing.compactCardPadding,
      onTap: onOpenChallenge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isComplete
                      ? custom.successContainer
                      : colors.secondaryContainer,
                  borderRadius: AppSpacing.borderSm,
                ),
                child: Icon(
                  isComplete
                      ? Icons.emoji_events_rounded
                      : Icons.flag_circle_rounded,
                  color: isComplete ? custom.success : colors.secondary,
                  size: 20,
                ),
              ),
              AppSpacing.hGapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Challenge · தினசரி சவால்',
                      style: AppTypography.tamil(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      isComplete
                          ? 'Completed for today!'
                          : '${challenge.totalCount} new words with examples',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              LanguageBadge(
                label: '${challenge.completedCount} / ${challenge.totalCount}',
                backgroundColor: isComplete
                    ? custom.successContainer
                    : colors.primaryContainer,
                foregroundColor: isComplete ? custom.success : colors.primary,
              ),
            ],
          ),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: challenge.words.map((word) {
              final done = challenge.isWordCompleted(word.id);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: done
                      ? custom.successContainer
                      : colors.surfaceContainerHigh,
                  borderRadius: AppSpacing.borderPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (done) ...[
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: custom.success,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      word.english,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: done ? custom.success : colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          AppSpacing.gapSm,
          ClipRRect(
            borderRadius: AppSpacing.borderPill,
            child: LinearProgressIndicator(
              value: challenge.progress,
              minHeight: 7,
              backgroundColor: colors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete ? custom.success : colors.secondary,
              ),
            ),
          ),
          AppSpacing.gapSm,
          Row(
            children: [
              if (streak > 0)
                LanguageBadge(
                  label: 'Streak: ${streak}d',
                  backgroundColor: custom.warningContainer,
                  foregroundColor: custom.warning,
                ),
              const Spacer(),
              TransliaButton(
                label: buttonLabel,
                icon: isComplete
                    ? Icons.check_circle_outline_rounded
                    : Icons.arrow_forward_rounded,
                size: TransliaButtonSize.small,
                onPressed: onOpenChallenge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
