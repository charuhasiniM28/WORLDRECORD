import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../models/auth_user.dart';
import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../providers/settings_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';
import 'progress_dashboard_screen.dart';
import 'settings_screen.dart';

/// User profile screen displaying personal information, live learning
/// statistics, unlocked achievements & XP rank, preferences, and session
/// actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.learningController,
    this.settingsController,
    this.session,
    this.isDarkMode = false,
    this.onToggleTheme,
    this.onReplayOnboarding,
    this.onOpenLogin,
    this.onLogout,
    this.onOpenSaved,
  });

  final LearningController learningController;
  final AppSettingsController? settingsController;
  final AuthSession? session;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onReplayOnboarding;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onLogout;
  final VoidCallback? onOpenSaved;

  String _formatMemberSince(DateTime date) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _openDashboard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProgressDashboardScreen(
          controller: learningController,
        ),
      ),
    );
  }

  void _openAchievements(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AchievementsScreen(
          controller: learningController,
        ),
      ),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LearningHistoryScreen(
          controller: learningController,
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    final controller = settingsController;
    if (controller == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settingsController: controller,
          learningController: learningController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final isGuest = session?.isGuest ?? false;
    final userName = session?.user.name ?? 'Translia Learner';
    final emailLabel = session == null
        ? 'Not signed in (offline)'
        : (isGuest ? 'Guest session (local)' : session!.user.email);
    final accountStatus =
        session == null ? 'Offline' : (isGuest ? 'Guest' : 'Active');
    final memberSince = session == null
        ? 'Offline learner'
        : _formatMemberSince(session!.user.createdAt);

    return ListenableBuilder(
      listenable: learningController,
      builder: (context, _) {
        final stats = learningController.stats;
        final direction = learningController.direction;
        final achievements = learningController.achievements;
        final unlockedBadges = achievements.unlocked;
        final todayActivity = stats.todayActivityCount();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile · சுயவிவரம்'),
            actions: [
              if (settingsController != null)
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => _openSettings(context),
                  icon: const Icon(Icons.settings_outlined),
                ),
              if (settingsController != null) AppSpacing.hGapXs,
            ],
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
                    // Hero Profile Header with Rank & XP
                    TransliaCard(
                      variant: TransliaCardVariant.gradient,
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.2),
                                  child: Text(
                                    session?.user.initials ?? 'TL',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              AppSpacing.hGapMd,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            userName,
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        AppSpacing.hGapXs,
                                        LanguageBadge(
                                          label: accountStatus,
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.22),
                                          foregroundColor: Colors.white,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      emailLabel,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: Colors.white
                                            .withValues(alpha: 0.88),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    AppSpacing.gapXs,
                                    Wrap(
                                      spacing: AppSpacing.xs,
                                      runSpacing: AppSpacing.xxs,
                                      children: [
                                        LanguageBadge(
                                          label:
                                              'Rank ${achievements.rankLevel}: ${achievements.rankTitle} · ${achievements.rankTitleTa}',
                                          isTamil: true,
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.2),
                                          foregroundColor: Colors.white,
                                        ),
                                        LanguageBadge(
                                          label: '${achievements.totalXp} XP',
                                          backgroundColor: AppColors.amberLight,
                                          foregroundColor:
                                              AppColors.lightTextPrimary,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          ClipRRect(
                            borderRadius: AppSpacing.borderPill,
                            child: LinearProgressIndicator(
                              value: achievements.rankProgress,
                              minHeight: 7,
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
                                  achievements.rankLevel == 5
                                      ? 'Highest rank achieved'
                                      : '${achievements.totalXp} / ${achievements.nextRankXp} XP to next rank',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color:
                                        Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ),
                              Text(
                                '${achievements.unlockedCount} / ${achievements.totalCount} badges',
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
                    AppSpacing.gapXl,
                    // Personal Information Section
                    const SectionHeader(
                      title: 'Personal Information',
                      subtitle: 'தனிப்பட்ட தகவல் · Account & profile details',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Full Name',
                            value: userName,
                          ),
                          const Divider(),
                          _InfoRow(
                            icon: Icons.mail_outline_rounded,
                            label: 'Email',
                            value: emailLabel,
                          ),
                          const Divider(),
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Member Since',
                            value: memberSince,
                          ),
                          const Divider(),
                          _InfoRow(
                            icon: Icons.translate_rounded,
                            label: 'Preferred Lookup',
                            value: direction.title,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Learning Statistics Section
                    SectionHeader(
                      title: 'Learning Statistics',
                      subtitle: 'கற்றல் புள்ளிவிவரங்கள்',
                      trailing: TextButton.icon(
                        onPressed: () => _openDashboard(context),
                        icon: const Icon(Icons.insights_rounded, size: 18),
                        label: const Text('Dashboard'),
                      ),
                    ),
                    AppSpacing.gapSm,
                    Row(
                      children: [
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.wordsLearned}',
                            label: 'Learned',
                            accent: colors.primary,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.savedWords}',
                            label: 'Saved',
                            accent: colors.secondary,
                            onTap: onOpenSaved,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.streakDays}d',
                            label: 'Streak',
                            accent: custom.warning,
                            onTap: () => _openAchievements(context),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Row(
                      children: [
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.completedQuizzes}',
                            label: 'Quizzes',
                            accent: colors.primary,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.overallAccuracyPercent}%',
                            label: 'Accuracy',
                            accent: custom.success,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '$todayActivity',
                            label: 'Today',
                            accent: custom.info,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      variant: TransliaCardVariant.filled,
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Daily Learning Goal',
                                style: theme.textTheme.titleSmall,
                              ),
                              const Spacer(),
                              LanguageBadge(label: '${stats.goalPercent}%'),
                            ],
                          ),
                          AppSpacing.gapXs,
                          ClipRRect(
                            borderRadius: AppSpacing.borderPill,
                            child: LinearProgressIndicator(
                              value: stats.goalProgress,
                              minHeight: 7,
                              backgroundColor: colors.surfaceContainerHigh,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.primary,
                              ),
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Text(
                            '${stats.wordsLearned} of ${stats.dailyGoal} words learned',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Achievements Preview Section
                    SectionHeader(
                      title: 'Achievements',
                      subtitle:
                          'சாதனைகள் · ${achievements.unlockedCount} of ${achievements.totalCount} badges unlocked',
                      trailing: TextButton.icon(
                        onPressed: () => _openAchievements(context),
                        icon: const Icon(Icons.emoji_events_outlined, size: 18),
                        label: const Text('View All'),
                      ),
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      onTap: () => _openAchievements(context),
                      child: unlockedBadges.isEmpty
                          ? Row(
                              children: [
                                Icon(
                                  Icons.emoji_events_outlined,
                                  color: colors.onSurfaceVariant,
                                ),
                                AppSpacing.hGapSm,
                                Expanded(
                                  child: Text(
                                    'Learn a word or complete a quiz to unlock your first badge.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            )
                          : Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: unlockedBadges.map((badge) {
                                final (color, bg) = switch (badge.tier) {
                                  AchievementTier.bronze => (
                                      custom.warning,
                                      custom.warningContainer,
                                    ),
                                  AchievementTier.silver => (
                                      custom.info,
                                      custom.infoContainer,
                                    ),
                                  AchievementTier.gold => (
                                      AppColors.amberDeep,
                                      AppColors.amberSoft,
                                    ),
                                  AchievementTier.platinum => (
                                      colors.primary,
                                      colors.primaryContainer,
                                    ),
                                };
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: AppSpacing.borderPill,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.workspace_premium_rounded,
                                        size: 16,
                                        color: color,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        badge.title,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: color,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    AppSpacing.gapXl,
                    // Preferences & Shortcuts
                    const SectionHeader(
                      title: 'Preferences',
                      subtitle: 'Customize your learning experience',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.insights_rounded,
                              color: colors.primary,
                            ),
                            title: const Text('Learning Progress Dashboard'),
                            subtitle: Text(
                              '${stats.wordsLearned} learned · ${stats.completedQuizzes} quizzes · ${stats.overallAccuracyPercent}% accuracy',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _openDashboard(context),
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.emoji_events_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Streaks & Achievements'),
                            subtitle: Text(
                              '${achievements.unlockedCount} badges · ${achievements.totalXp} XP',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _openAchievements(context),
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.history_rounded,
                              color: colors.primary,
                            ),
                            title: const Text('Learning History'),
                            subtitle: Text(
                              '${learningController.learningHistory.length} logged items',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _openHistory(context),
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.swap_horiz_rounded,
                              color: colors.primary,
                            ),
                            title: const Text('Lookup Direction'),
                            subtitle: Text(direction.title),
                            trailing: LanguageBadge(label: direction.shortLabel),
                            onTap: () {
                              learningController.setDirection(
                                direction == LanguageDirection.englishToTamil
                                    ? LanguageDirection.tamilToEnglish
                                    : LanguageDirection.englishToTamil,
                              );
                            },
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: Icon(
                              isDarkMode
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: colors.primary,
                            ),
                            title: const Text('Dark Mode'),
                            subtitle: Text(isDarkMode ? 'Enabled' : 'Disabled'),
                            value: isDarkMode,
                            onChanged: onToggleTheme == null
                                ? null
                                : (_) => onToggleTheme!(),
                          ),
                          if (settingsController != null) ...[
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.settings_outlined,
                                color: colors.primary,
                              ),
                              title: const Text('Settings'),
                              subtitle: const Text(
                                'Theme, language, notifications & sound',
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right_rounded),
                              onTap: () => _openSettings(context),
                            ),
                          ],
                          if (onReplayOnboarding != null) ...[
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.auto_stories_outlined,
                                color: colors.primary,
                              ),
                              title: const Text('Replay Onboarding'),
                              subtitle: const Text(
                                'Revisit dictionary feature tour',
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right_rounded),
                              onTap: onReplayOnboarding,
                            ),
                          ],
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    if (session != null && !isGuest && onLogout != null)
                      TransliaButton(
                        label: 'Logout · வெளியேறு',
                        icon: Icons.logout_rounded,
                        variant: TransliaButtonVariant.destructive,
                        size: TransliaButtonSize.large,
                        fullWidth: true,
                        onPressed: onLogout,
                      )
                    else if (onOpenLogin != null)
                      TransliaButton(
                        label: 'Sign In / Create Account',
                        icon: Icons.login_rounded,
                        size: TransliaButtonSize.large,
                        fullWidth: true,
                        onPressed: onOpenLogin,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          AppSpacing.hGapSm,
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Text(
              value,
              style: AppTypography.tamil(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.value,
    required this.label,
    this.accent,
    this.onTap,
  });

  final String value;
  final String label;
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransliaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
