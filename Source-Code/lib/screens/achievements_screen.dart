import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

enum _BadgeFilter { all, unlocked, locked }

/// Dedicated Learning Streak & Achievements screen displaying consecutive-day
/// streaks, XP & rank progression, milestone rewards, and unlockable badges.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({
    super.key,
    required this.controller,
  });

  final LearningController controller;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  _BadgeFilter _filter = _BadgeFilter.all;

  (IconData, Color, Color) _tierStyle(
    BuildContext context,
    AchievementTier tier,
    bool unlocked,
  ) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;

    if (!unlocked) {
      return (
        Icons.lock_outline_rounded,
        colors.onSurfaceVariant,
        colors.surfaceContainerHigh,
      );
    }
    return switch (tier) {
      AchievementTier.bronze => (
          Icons.military_tech_rounded,
          custom.warning,
          custom.warningContainer,
        ),
      AchievementTier.silver => (
          Icons.workspace_premium_rounded,
          custom.info,
          custom.infoContainer,
        ),
      AchievementTier.gold => (
          Icons.emoji_events_rounded,
          AppColors.amberDeep,
          AppColors.amberSoft,
        ),
      AchievementTier.platinum => (
          Icons.auto_awesome_rounded,
          colors.primary,
          colors.primaryContainer,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final snapshot = widget.controller.achievements;
        final visibleBadges = switch (_filter) {
          _BadgeFilter.all => snapshot.achievements,
          _BadgeFilter.unlocked => snapshot.unlocked,
          _BadgeFilter.locked => snapshot.locked,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Streaks & Badges · சாதனைகள்'),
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
                    // Hero Streak, Rank & XP Card
                    TransliaCard(
                      variant: TransliaCardVariant.gradient,
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: AppSpacing.borderMd,
                                ),
                                child: const Icon(
                                  Icons.local_fire_department_rounded,
                                  color: AppColors.amberLight,
                                  size: 30,
                                ),
                              ),
                              AppSpacing.hGapSm,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${snapshot.streakDays}-Day Streak',
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Rank ${snapshot.rankLevel}: ${snapshot.rankTitle} · ${snapshot.rankTitleTa}',
                                      style: AppTypography.tamil(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        height: 1.35,
                                        color: Colors.white
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              LanguageBadge(
                                label: '${snapshot.totalXp} XP',
                                backgroundColor: AppColors.amberLight,
                                foregroundColor: AppColors.lightTextPrimary,
                              ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          ClipRRect(
                            borderRadius: AppSpacing.borderPill,
                            child: LinearProgressIndicator(
                              value: snapshot.rankProgress,
                              minHeight: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.22),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  snapshot.rankLevel == 5
                                      ? 'Max rank reached!'
                                      : '${snapshot.totalXp} / ${snapshot.nextRankXp} XP to next rank',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                              Text(
                                '${snapshot.unlockedCount} / ${snapshot.totalCount} badges',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,
                    // Streak Milestone Rewards
                    const SectionHeader(
                      title: 'Streak Milestones',
                      subtitle: 'Rewards for consistent daily learning',
                    ),
                    AppSpacing.gapSm,
                    Row(
                      children: [
                        Expanded(
                          child: _MilestoneTile(
                            days: 1,
                            label: 'Starter',
                            reward: '+25 XP',
                            reached: snapshot.streakDays >= 1,
                          ),
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: _MilestoneTile(
                            days: 3,
                            label: 'Consistent',
                            reward: 'Flame Crown',
                            reached: snapshot.streakDays >= 3,
                          ),
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: _MilestoneTile(
                            days: 7,
                            label: 'Champion',
                            reward: 'Gold Halo',
                            reached: snapshot.streakDays >= 7,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXl,
                    // Achievements & Badges
                    const SectionHeader(
                      title: 'Achievements & Badges',
                      subtitle: 'Earn XP and unlock rewards as you learn',
                    ),
                    AppSpacing.gapSm,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: Text('All (${snapshot.totalCount})'),
                          selected: _filter == _BadgeFilter.all,
                          onSelected: (_) =>
                              setState(() => _filter = _BadgeFilter.all),
                        ),
                        ChoiceChip(
                          label: Text('Unlocked (${snapshot.unlockedCount})'),
                          selected: _filter == _BadgeFilter.unlocked,
                          onSelected: (_) =>
                              setState(() => _filter = _BadgeFilter.unlocked),
                        ),
                        ChoiceChip(
                          label: Text('Locked (${snapshot.locked.length})'),
                          selected: _filter == _BadgeFilter.locked,
                          onSelected: (_) =>
                              setState(() => _filter = _BadgeFilter.locked),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    if (visibleBadges.isEmpty)
                      TransliaCard(
                        padding: AppSpacing.cardPadding,
                        child: Text(
                          _filter == _BadgeFilter.locked
                              ? 'All badges unlocked — incredible work!'
                              : 'Keep learning to unlock your first badge!',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ...visibleBadges.map((badge) {
                        final (icon, accent, bg) =
                            _tierStyle(context, badge.tier, badge.isUnlocked);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: TransliaCard(
                            variant: badge.isUnlocked
                                ? TransliaCardVariant.elevated
                                : TransliaCardVariant.filled,
                            padding: AppSpacing.compactCardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: AppSpacing.borderMd,
                                      ),
                                      child: Icon(icon, color: accent, size: 24),
                                    ),
                                    AppSpacing.hGapSm,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: AppSpacing.xs,
                                            runSpacing: AppSpacing.xxs,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                badge.title,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                badge.titleTa,
                                                style: AppTypography.tamil(
                                                  fontSize: 12,
                                                  height: 1.35,
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            badge.description,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (badge.isUnlocked)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: custom.success,
                                        size: 22,
                                      ),
                                  ],
                                ),
                                AppSpacing.gapSm,
                                ClipRRect(
                                  borderRadius: AppSpacing.borderPill,
                                  child: LinearProgressIndicator(
                                    value: badge.progress,
                                    minHeight: 6,
                                    backgroundColor:
                                        colors.surfaceContainerHigh,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      badge.isUnlocked
                                          ? custom.success
                                          : colors.primary,
                                    ),
                                  ),
                                ),
                                AppSpacing.gapXs,
                                Row(
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: AppSpacing.xs,
                                        runSpacing: AppSpacing.xxs,
                                        children: [
                                          LanguageBadge(
                                            label: badge.tier.label,
                                            backgroundColor: bg,
                                            foregroundColor: accent,
                                          ),
                                          LanguageBadge(
                                            label:
                                                '+${badge.rewardXp} XP · ${badge.rewardLabel}',
                                            backgroundColor:
                                                colors.surfaceContainerHigh,
                                            foregroundColor:
                                                colors.onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                    AppSpacing.hGapXs,
                                    Text(
                                      '${badge.current > badge.target ? badge.target : badge.current} / ${badge.target}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: badge.isUnlocked
                                            ? custom.success
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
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

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.days,
    required this.label,
    required this.reward,
    required this.reached,
  });

  final int days;
  final String label;
  final String reward;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return TransliaCard(
      variant:
          reached ? TransliaCardVariant.elevated : TransliaCardVariant.filled,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          Icon(
            reached
                ? Icons.local_fire_department_rounded
                : Icons.lock_clock_rounded,
            color: reached ? custom.warning : colors.onSurfaceVariant,
            size: 22,
          ),
          AppSpacing.gapXxs,
          Text(
            '${days}d',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: reached ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            reward,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10.5,
              color: reached ? custom.success : colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
