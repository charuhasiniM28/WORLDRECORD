import 'package:material_ui/material_ui.dart';

import '../models/auth_user.dart';
import '../models/dictionary_entry.dart';
import '../models/learning_stats.dart';
import '../models/recent_search.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'achievements_screen.dart';
import 'category_words_screen.dart';
import 'daily_challenge_screen.dart';
import 'english_to_tamil_search_screen.dart';
import 'level_words_screen.dart';
import 'progress_dashboard_screen.dart';
import 'tamil_to_english_search_screen.dart';
import 'word_detail_screen.dart';

/// Translia's main Home Dashboard featuring personalized bilingual greeting,
/// instant Tamil–English search, language direction selector, daily word card,
/// and live learning statistics.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.session,
    this.learningController,
    this.onToggleTheme,
    this.onReplayOnboarding,
    this.onOpenLogin,
    this.onLogout,
    this.onOpenSaved,
  });

  final AuthSession? session;
  final LearningController? learningController;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onReplayOnboarding;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onLogout;
  final VoidCallback? onOpenSaved;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LearningController _controller;
  late final bool _ownsController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.learningController == null;
    _controller = widget.learningController ?? LearningController();
    _searchController = TextEditingController(text: _controller.searchQuery);
    if (!_controller.isInitialized) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openWordDetail(DictionaryEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          controller: _controller,
          entry: entry,
        ),
      ),
    );
  }

  void _openRecentSearch(RecentSearchItem item) {
    final lower = item.query.trim().toLowerCase();
    for (final entry in _controller.entries) {
      if (entry.english.toLowerCase() == lower ||
          entry.tamil.toLowerCase() == lower) {
        _openWordDetail(entry);
        return;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => item.isTamil
            ? TamilToEnglishSearchScreen(
                controller: _controller,
                initialQuery: item.query,
              )
            : EnglishToTamilSearchScreen(
                controller: _controller,
                initialQuery: item.query,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded, color: colors.primary, size: 22),
            AppSpacing.hGapXs,
            const Text('Translia'),
          ],
        ),
        actions: [
          if (widget.onReplayOnboarding != null)
            IconButton(
              tooltip: 'View onboarding',
              onPressed: widget.onReplayOnboarding,
              icon: const Icon(Icons.auto_stories_outlined),
            ),
          if (widget.session != null &&
              !widget.session!.isGuest &&
              widget.onLogout != null)
            IconButton(
              tooltip: 'Logout',
              onPressed: widget.onLogout,
              icon: Icon(Icons.logout_rounded, color: colors.error),
            )
          else if (widget.onOpenLogin != null)
            IconButton(
              tooltip: 'Sign in',
              onPressed: widget.onOpenLogin,
              icon: const Icon(Icons.login_rounded),
            ),
          if (widget.onToggleTheme != null)
            IconButton(
              tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
              onPressed: widget.onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          AppSpacing.hGapXs,
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final direction = _controller.direction;
                final dailyWord = _controller.dailyWord;
                final stats = _controller.stats;
                final query = _controller.searchQuery.trim();
                final results = _controller.searchResults;
                final exploreWords = _controller.entries
                    .where((entry) => entry.id != dailyWord.id)
                    .take(4)
                    .toList();

                return ListView(
                  padding: AppSpacing.screenPadding,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    _GreetingHeader(
                      session: widget.session,
                      onSignIn: widget.onOpenLogin,
                    ),
                    AppSpacing.gapMd,
                    _SearchBar(
                      controller: _searchController,
                      hintText: direction.searchHint,
                      hasQuery: query.isNotEmpty,
                      onChanged: _controller.updateSearchQuery,
                      onSubmitted: _controller.recordSearch,
                      onClear: () {
                        _searchController.clear();
                        _controller.clearSearch();
                      },
                    ),
                    if (query.isNotEmpty) ...[
                      AppSpacing.gapSm,
                      _SearchResultsSection(
                        query: query,
                        results: results,
                        direction: direction,
                        controller: _controller,
                        onTapEntry: _openWordDetail,
                      ),
                    ] else ...[
                      AppSpacing.gapLg,
                      RecentSearchesSection(
                        controller: _controller,
                        onSelectItem: _openRecentSearch,
                      ),
                    ],
                    AppSpacing.gapLg,
                    const SectionHeader(
                      title: 'Language Options',
                      subtitle: 'Choose your lookup direction',
                    ),
                    AppSpacing.gapSm,
                    _LanguageSelector(
                      selected: direction,
                      onChanged: _controller.setDirection,
                    ),
                    AppSpacing.gapXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EnglishToTamilSearchScreen(
                                  controller: _controller,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.search_rounded, size: 18),
                          label: const Text('EN → Tamil'),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TamilToEnglishSearchScreen(
                                  controller: _controller,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.translate_rounded, size: 18),
                          label: const Text('Tamil → EN'),
                        ),
                      ],
                    ),
                    AppSpacing.gapXl,
                    _DailyWordCard(
                      entry: dailyWord,
                      direction: direction,
                      isBookmarked: _controller.isBookmarked(dailyWord.id),
                      isLearned: _controller.isLearned(dailyWord.id),
                      onToggleBookmark: () =>
                          _controller.toggleBookmark(dailyWord.id),
                      onToggleLearned: () =>
                          _controller.toggleLearned(dailyWord.id),
                      onTap: () => _openWordDetail(dailyWord),
                    ),
                    AppSpacing.gapMd,
                    DailyChallengeCard(
                      challenge: _controller.dailyChallenge,
                      streak: _controller.challengeStreak,
                      onOpenChallenge: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DailyChallengeScreen(
                              controller: _controller,
                            ),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapXl,
                    SectionHeader(
                      title: 'Learning Statistics',
                      subtitle: 'Track your daily Tamil–English progress',
                      trailing: TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressDashboardScreen(
                                controller: _controller,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.insights_rounded, size: 18),
                        label: const Text('Dashboard'),
                      ),
                    ),
                    AppSpacing.gapSm,
                    _DailyGoalCard(stats: stats),
                    AppSpacing.gapSm,
                    _StatsGrid(
                      stats: stats,
                      onTapSaved: widget.onOpenSaved,
                      onTapStreak: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AchievementsScreen(
                              controller: _controller,
                            ),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapXl,
                    VocabularyLevelsSection(
                      controller: _controller,
                      onSelectLevel: (level) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LevelWordsScreen(
                              controller: _controller,
                              level: level,
                            ),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapXl,
                    VocabularyCategoriesSection(
                      controller: _controller,
                      onSelectCategory: (category) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CategoryWordsScreen(
                              controller: _controller,
                              category: category,
                            ),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapXl,
                    const SectionHeader(
                      title: 'Explore Words',
                      subtitle: 'Tap any word to inspect examples & save it',
                    ),
                    AppSpacing.gapSm,
                    ...exploreWords.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: _DictionaryWordTile(
                          entry: entry,
                          direction: direction,
                          isBookmarked: _controller.isBookmarked(entry.id),
                          isLearned: _controller.isLearned(entry.id),
                          onToggleBookmark: () =>
                              _controller.toggleBookmark(entry.id),
                          onTap: () => _openWordDetail(entry),
                        ),
                      ),
                    ),
                    AppSpacing.gapMd,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({this.session, this.onSignIn});

  final AuthSession? session;
  final VoidCallback? onSignIn;

  (String, String) _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return ('Good morning', 'காலை வணக்கம்');
    if (hour < 17) return ('Good afternoon', 'மதிய வணக்கம்');
    return ('Good evening', 'மாலை வணக்கம்');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final (enGreeting, taGreeting) = _timeGreeting();
    final userName = session?.user.name ?? 'Learner';
    final firstName = userName.trim().split(RegExp(r'\s+')).first;
    final isGuest = session?.isGuest ?? false;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '$enGreeting, $firstName',
                      style: theme.textTheme.headlineMedium,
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
                      foregroundColor:
                          isGuest ? custom.warning : custom.success,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '$taGreeting · Ready to learn a new word?',
                style: AppTypography.tamil(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AppSpacing.hGapSm,
        if (session != null)
          CircleAvatar(
            radius: 22,
            backgroundColor: isGuest
                ? colors.secondaryContainer
                : colors.primaryContainer,
            child: Text(
              session!.user.initials,
              style: theme.textTheme.titleSmall?.copyWith(
                color: isGuest
                    ? colors.onSecondaryContainer
                    : colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
        else if (onSignIn != null)
          TransliaButton(
            label: 'Sign In',
            size: TransliaButtonSize.small,
            variant: TransliaButtonVariant.outlined,
            onPressed: onSignIn,
          ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.hintText,
    required this.hasQuery,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
        suffixIcon: hasQuery
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: AppSpacing.borderPill,
          borderSide: BorderSide(color: custom.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderPill,
          borderSide: BorderSide(color: custom.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderPill,
          borderSide: BorderSide(
            color: colors.primary,
            width: AppSpacing.borderFocus,
          ),
        ),
      ),
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  const _SearchResultsSection({
    required this.query,
    required this.results,
    required this.direction,
    required this.controller,
    required this.onTapEntry,
  });

  final String query;
  final List<DictionaryEntry> results;
  final LanguageDirection direction;
  final LearningController controller;
  final ValueChanged<DictionaryEntry> onTapEntry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (results.isEmpty) {
      return TransliaCard(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: Text(
                'No words found for "$query". Try another English or Tamil term.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${results.length} matching ${results.length == 1 ? 'word' : 'words'}',
          style: theme.textTheme.labelMedium,
        ),
        AppSpacing.gapXs,
        ...results.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _DictionaryWordTile(
              entry: entry,
              direction: direction,
              isBookmarked: controller.isBookmarked(entry.id),
              isLearned: controller.isLearned(entry.id),
              onToggleBookmark: () => controller.toggleBookmark(entry.id),
              onTap: () => onTapEntry(entry),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.selected, required this.onChanged});

  final LanguageDirection selected;
  final ValueChanged<LanguageDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _LanguageOptionTile(
            direction: LanguageDirection.englishToTamil,
            isSelected: selected == LanguageDirection.englishToTamil,
            onTap: () => onChanged(LanguageDirection.englishToTamil),
          ),
        ),
        AppSpacing.hGapSm,
        Expanded(
          child: _LanguageOptionTile(
            direction: LanguageDirection.tamilToEnglish,
            isSelected: selected == LanguageDirection.tamilToEnglish,
            onTap: () => onChanged(LanguageDirection.tamilToEnglish),
          ),
        ),
      ],
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.direction,
    required this.isSelected,
    required this.onTap,
  });

  final LanguageDirection direction;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isSelected ? colors.primaryContainer : colors.surface,
        borderRadius: AppSpacing.borderMd,
        border: Border.all(
          color: isSelected ? colors.primary : custom.cardBorder,
          width: isSelected ? AppSpacing.borderFocus : AppSpacing.borderThin,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppSpacing.borderMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.borderMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: AppSpacing.iconSm,
                      color: isSelected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    AppSpacing.hGapXxs,
                    Text(
                      direction.shortLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  direction.title,
                  style: direction == LanguageDirection.tamilToEnglish
                      ? AppTypography.tamil(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: isSelected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        )
                      : theme.textTheme.titleSmall?.copyWith(
                          color: isSelected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyWordCard extends StatelessWidget {
  const _DailyWordCard({
    required this.entry,
    required this.direction,
    required this.isBookmarked,
    required this.isLearned,
    required this.onToggleBookmark,
    required this.onToggleLearned,
    required this.onTap,
  });

  final DictionaryEntry entry;
  final LanguageDirection direction;
  final bool isBookmarked;
  final bool isLearned;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleLearned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;
    final primaryWord = isTamilPrimary ? entry.tamil : entry.english;
    final secondaryWord = isTamilPrimary ? entry.english : entry.tamil;
    final meaning = isTamilPrimary ? entry.meaningEn : entry.meaningTa;

    return TransliaCard(
      variant: TransliaCardVariant.gradient,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LanguageBadge(
                label: 'Word of the Day · இன்றைய சொல்',
                isTamil: true,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
              ),
              const Spacer(),
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
                onPressed: onToggleBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? AppColors.amberLight : Colors.white,
                ),
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            primaryWord,
            style: isTamilPrimary
                ? AppTypography.tamil(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: Colors.white,
                  )
                : theme.textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                secondaryWord,
                style: isTamilPrimary
                    ? theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      )
                    : AppTypography.tamil(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
              ),
              Text(
                '· ${entry.pronunciation} · ${entry.partOfSpeech}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            meaning,
            style: isTamilPrimary
                ? theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  )
                : AppTypography.tamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
          ),
          AppSpacing.gapMd,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.icon(
                onPressed: onToggleLearned,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isLearned ? AppColors.successSoftLight : Colors.white,
                  foregroundColor:
                      isLearned ? AppColors.successLight : AppColors.indigo,
                ),
                icon: Icon(
                  isLearned
                      ? Icons.check_circle_rounded
                      : Icons.school_outlined,
                  size: AppSpacing.iconMd,
                ),
                label: Text(isLearned ? 'Learned' : 'Mark Learned'),
              ),
              TextButton.icon(
                onPressed: onTap,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Examples'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.stats});

  final LearningStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TransliaCard(
      padding: AppSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_rounded, color: colors.primary, size: 20),
              AppSpacing.hGapXs,
              Expanded(
                child: Text('Daily Learning Goal', style: theme.textTheme.titleSmall),
              ),
              LanguageBadge(label: '${stats.goalPercent}%'),
            ],
          ),
          AppSpacing.gapXs,
          ClipRRect(
            borderRadius: AppSpacing.borderPill,
            child: LinearProgressIndicator(
              value: stats.goalProgress,
              minHeight: 8,
              backgroundColor: colors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          AppSpacing.gapXxs,
          Text(
            '${stats.wordsLearned} of ${stats.dailyGoal} words learned',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.stats,
    this.onTapSaved,
    this.onTapStreak,
  });

  final LearningStats stats;
  final VoidCallback? onTapSaved;
  final VoidCallback? onTapStreak;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.school_rounded,
                value: '${stats.wordsLearned}',
                label: 'Words Learned',
                accent: colors.primary,
                background: colors.primaryContainer,
              ),
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: _StatTile(
                icon: Icons.local_fire_department_rounded,
                value: '${stats.streakDays}d',
                label: 'Day Streak',
                accent: custom.warning,
                background: custom.warningContainer,
                onTap: onTapStreak,
              ),
            ),
          ],
        ),
        AppSpacing.gapSm,
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.bookmark_rounded,
                value: '${stats.savedWords}',
                label: 'Saved Words',
                accent: colors.secondary,
                background: colors.secondaryContainer,
                onTap: onTapSaved,
              ),
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: _StatTile(
                icon: Icons.search_rounded,
                value: '${stats.searchesToday}',
                label: 'Searches Today',
                accent: custom.info,
                background: custom.infoContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    required this.background,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransliaCard(
      padding: AppSpacing.compactCardPadding,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DictionaryWordTile extends StatelessWidget {
  const _DictionaryWordTile({
    required this.entry,
    required this.direction,
    required this.isBookmarked,
    required this.isLearned,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final DictionaryEntry entry;
  final LanguageDirection direction;
  final bool isBookmarked;
  final bool isLearned;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;

    return TransliaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      isTamilPrimary ? entry.tamil : entry.english,
                      style: isTamilPrimary
                          ? AppTypography.tamil(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              color: colors.onSurface,
                            )
                          : theme.textTheme.titleSmall,
                    ),
                    Text(
                      isTamilPrimary ? entry.english : entry.tamil,
                      style: isTamilPrimary
                          ? theme.textTheme.bodyMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            )
                          : AppTypography.tamil(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              color: colors.primary,
                            ),
                    ),
                    if (isLearned)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: custom.success,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isTamilPrimary ? entry.meaningEn : entry.meaningTa,
                  style: isTamilPrimary
                      ? theme.textTheme.bodySmall
                      : AppTypography.tamil(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                          color: colors.onSurfaceVariant,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
            onPressed: onToggleBookmark,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? colors.tertiary : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
