import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../providers/settings_controller.dart';
import '../services/preferences_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Application settings screen covering theme mode (Light / Dark / System),
/// language preferences, notification settings, sound controls, and locally
/// persisted bookmarks, history, and progress management.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsController,
    required this.learningController,
  });

  final AppSettingsController settingsController;
  final LearningController learningController;

  TimeOfDay _parseReminderTime(String value) {
    final parts = value.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 8 : 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30;
    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseReminderTime(settingsController.reminderTime),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    await settingsController.setReminderTime('$hh:$mm');
  }

  Future<void> _confirmResetData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset learning data?'),
        content: const Text(
          'This clears all locally saved bookmarks, recent searches, learning history, quiz scores, daily challenge state, and progress. Your app settings stay intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await learningController.resetAllLearningData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Local learning data reset.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        settingsController,
        learningController,
      ]),
      builder: (context, _) {
        final stats = learningController.stats;
        final direction = learningController.direction;
        final historyCount = learningController.learningHistory.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings · அமைப்புகள்'),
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
                    // Appearance
                    const SectionHeader(
                      title: 'Appearance',
                      subtitle: 'தோற்றம் · Choose Light, Dark, or System theme',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            avatar: const Icon(
                              Icons.light_mode_outlined,
                              size: 16,
                            ),
                            label: const Text('Light'),
                            selected:
                                settingsController.themeMode == ThemeMode.light,
                            onSelected: (_) => settingsController
                                .setThemeMode(ThemeMode.light),
                          ),
                          ChoiceChip(
                            avatar: const Icon(
                              Icons.dark_mode_outlined,
                              size: 16,
                            ),
                            label: const Text('Dark'),
                            selected:
                                settingsController.themeMode == ThemeMode.dark,
                            onSelected: (_) => settingsController
                                .setThemeMode(ThemeMode.dark),
                          ),
                          ChoiceChip(
                            avatar: const Icon(
                              Icons.settings_brightness_outlined,
                              size: 16,
                            ),
                            label: const Text('System'),
                            selected: settingsController.themeMode ==
                                ThemeMode.system,
                            onSelected: (_) => settingsController
                                .setThemeMode(ThemeMode.system),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Language Preferences
                    const SectionHeader(
                      title: 'Language Preferences',
                      subtitle: 'மொழி விருப்பங்கள் · Lookup & display language',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'App Display Language',
                            style: theme.textTheme.titleSmall,
                          ),
                          AppSpacing.gapXs,
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: AppLanguage.values.map((language) {
                              return ChoiceChip(
                                label: Text(
                                  language.label,
                                  style: language == AppLanguage.tamil
                                      ? AppTypography.tamil(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          height: 1.25,
                                          color: colors.onSurface,
                                        )
                                      : null,
                                ),
                                selected:
                                    settingsController.appLanguage == language,
                                onSelected: (_) =>
                                    settingsController.setAppLanguage(language),
                              );
                            }).toList(),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Divider(height: 1),
                          ),
                          Text(
                            'Default Lookup Direction',
                            style: theme.textTheme.titleSmall,
                          ),
                          AppSpacing.gapXs,
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: LanguageDirection.values.map((dir) {
                              return ChoiceChip(
                                label: Text(dir.shortLabel),
                                selected: direction == dir,
                                onSelected: (_) =>
                                    learningController.setDirection(dir),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Notification Settings
                    const SectionHeader(
                      title: 'Notifications',
                      subtitle: 'அறிவிப்புகள் · Reminders & streak alerts',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: Icon(
                              Icons.notifications_active_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Daily Vocabulary Reminders'),
                            subtitle: const Text(
                              'Get notified for each day’s 3 new words',
                            ),
                            value: settingsController.dailyReminders,
                            onChanged: settingsController.setDailyReminders,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              Icons.schedule_rounded,
                              color: colors.primary,
                            ),
                            title: const Text('Reminder Time'),
                            subtitle: Text(
                              settingsController.dailyReminders
                                  ? 'Daily at ${settingsController.reminderTime}'
                                  : 'Enable reminders to customize',
                            ),
                            trailing:
                                LanguageBadge(label: settingsController.reminderTime),
                            enabled: settingsController.dailyReminders,
                            onTap: () => _pickReminderTime(context),
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.quiz_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Quiz & Challenge Alerts'),
                            subtitle: const Text(
                              'Friendly prompts for practice activities',
                            ),
                            value: settingsController.quizAlerts,
                            onChanged: settingsController.setQuizAlerts,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.local_fire_department_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Streak Protection Alerts'),
                            subtitle: const Text(
                              'Remind me before my learning streak resets',
                            ),
                            value: settingsController.streakAlerts,
                            onChanged: settingsController.setStreakAlerts,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Sound Controls
                    const SectionHeader(
                      title: 'Sound & Audio Controls',
                      subtitle: 'ஒலி அமைப்புகள் · Pronunciation & feedback',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: Icon(
                              Icons.volume_up_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Sound Effects'),
                            subtitle: const Text(
                              'Play subtle feedback cues during quizzes',
                            ),
                            value: settingsController.soundEffects,
                            onChanged: settingsController.setSoundEffects,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.record_voice_over_outlined,
                              color: colors.primary,
                            ),
                            title: const Text('Auto-Pronounce Words'),
                            subtitle: const Text(
                              'Read new vocabulary aloud automatically',
                            ),
                            value: settingsController.autoPronounce,
                            onChanged: settingsController.setAutoPronounce,
                          ),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.md,
                              AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.speed_rounded,
                                      size: 20,
                                      color: colors.primary,
                                    ),
                                    AppSpacing.hGapXs,
                                    Expanded(
                                      child: Text(
                                        'Speech Speed',
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    LanguageBadge(
                                      label:
                                          '${settingsController.speechRate.toStringAsFixed(2)}x',
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: settingsController.speechRate,
                                  min: 0.25,
                                  max: 0.85,
                                  divisions: 6,
                                  label:
                                      '${settingsController.speechRate.toStringAsFixed(2)}x',
                                  onChanged: settingsController.setSpeechRate,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Local Data & Persistence Summary
                    const SectionHeader(
                      title: 'Local Data & Persistence',
                      subtitle:
                          'உள்ளூர் தரவு · Saved offline on this device',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        children: [
                          _DataRow(
                            icon: Icons.bookmark_rounded,
                            label: 'Bookmarks Saved',
                            value: '${stats.savedWords} words',
                          ),
                          const Divider(),
                          _DataRow(
                            icon: Icons.history_rounded,
                            label: 'Learning History',
                            value: '$historyCount items',
                          ),
                          const Divider(),
                          _DataRow(
                            icon: Icons.insights_rounded,
                            label: 'Learning Progress',
                            value:
                                '${stats.wordsLearned} learned · ${stats.completedQuizzes} quizzes · ${stats.streakDays}d streak',
                          ),
                          AppSpacing.gapMd,
                          TransliaButton(
                            label: 'Reset Learning Data',
                            icon: Icons.delete_sweep_outlined,
                            variant: TransliaButtonVariant.destructive,
                            fullWidth: true,
                            onPressed: () => _confirmResetData(context),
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

class _DataRow extends StatelessWidget {
  const _DataRow({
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
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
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
