import 'package:material_ui/material_ui.dart';

import '../models/auth_user.dart';
import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';
import 'progress_dashboard_screen.dart';

/// User profile, learning summary, theme/language settings, and session actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.learningController,
    this.session,
    this.isDarkMode = false,
    this.onToggleTheme,
    this.onReplayOnboarding,
    this.onOpenLogin,
    this.onLogout,
    this.onOpenSaved,
  });

  final LearningController learningController;
  final AuthSession? session;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onReplayOnboarding;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onLogout;
  final VoidCallback? onOpenSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final isGuest = session?.isGuest ?? false;
    final userName = session?.user.name ?? 'Translia Learner';
    final userSubtitle = session == null
        ? 'Offline profile'
        : (isGuest ? 'Local guest session' : session!.user.email);

    return ListenableBuilder(
      listenable: learningController,
      builder: (context, _) {
        final stats = learningController.stats;
        final direction = learningController.direction;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile · சுயவிவரம்')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    TransliaCard(
                      variant: TransliaCardVariant.elevated,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: isGuest
                                ? colors.secondaryContainer
                                : colors.primaryContainer,
                            child: Text(
                              session?.user.initials ?? 'TL',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: isGuest
                                    ? colors.onSecondaryContainer
                                    : colors.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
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
                                        style: theme.textTheme.titleLarge,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (session != null) ...[
                                      AppSpacing.hGapXs,
                                      LanguageBadge(
                                        label: isGuest ? 'Guest' : 'Active',
                                        backgroundColor: isGuest
                                            ? custom.warningContainer
                                            : custom.successContainer,
                                        foregroundColor: isGuest
                                            ? custom.warning
                                            : custom.success,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  userSubtitle,
                                  style: theme.textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapMd,
                    Row(
                      children: [
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.wordsLearned}',
                            label: 'Learned',
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.savedWords}',
                            label: 'Saved',
                            onTap: onOpenSaved,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _MiniMetric(
                            value: '${stats.streakDays}d',
                            label: 'Streak',
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXl,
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
                            trailing:
                                const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ProgressDashboardScreen(
                                    controller: learningController,
                                  ),
                                ),
                              );
                            },
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.emoji_events_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Streaks & Achievements'),
                            subtitle: Text(
                              '${learningController.achievements.unlockedCount} badges · ${learningController.achievements.totalXp} XP',
                            ),
                            trailing:
                                const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AchievementsScreen(
                                    controller: learningController,
                                  ),
                                ),
                              );
                            },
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
                            trailing:
                                const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LearningHistoryScreen(
                                    controller: learningController,
                                  ),
                                ),
                              );
                            },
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

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.value, required this.label, this.onTap});

  final String value;
  final String label;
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
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
