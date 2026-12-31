import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/learning_history_entry.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'english_to_tamil_search_screen.dart';
import 'tamil_to_english_search_screen.dart';
import 'word_detail_screen.dart';

enum _HistoryFilter { all, words, translations, activities }

/// Displays a chronological, searchable, filterable log of previously studied
/// words, translation lookups, and completed practice activities with one-tap
/// revisit navigation.
class LearningHistoryScreen extends StatefulWidget {
  const LearningHistoryScreen({
    super.key,
    required this.controller,
  });

  final LearningController controller;

  @override
  State<LearningHistoryScreen> createState() => _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends State<LearningHistoryScreen> {
  final _searchController = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear learning history?'),
        content: const Text(
          'This removes your logged words, translations, and completed activities. Your bookmarks and progress totals stay intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearLearningHistory();
      if (mounted) {
        setState(() {
          _query = '';
          _filter = _HistoryFilter.all;
          _searchController.clear();
        });
      }
    }
  }

  DictionaryEntry? _findEntry(LearningHistoryEntry item) {
    if (item.entryId != null) {
      for (final entry in widget.controller.entries) {
        if (entry.id == item.entryId) return entry;
      }
    }
    final lower = item.title.trim().toLowerCase();
    for (final entry in widget.controller.entries) {
      if (entry.english.toLowerCase() == lower ||
          entry.tamil.toLowerCase() == lower) {
        return entry;
      }
    }
    return null;
  }

  void _revisitItem(LearningHistoryEntry item) {
    if (item.type == LearningActivityType.wordStudied ||
        item.type == LearningActivityType.translation) {
      final entry = _findEntry(item);
      if (entry != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => WordDetailScreen(
              controller: widget.controller,
              entry: entry,
            ),
          ),
        );
        return;
      }
      if (item.type == LearningActivityType.translation) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => item.isTamilQuery
                ? TamilToEnglishSearchScreen(
                    controller: widget.controller,
                    initialQuery: item.title,
                  )
                : EnglishToTamilSearchScreen(
                    controller: widget.controller,
                    initialQuery: item.title,
                  ),
          ),
        );
        return;
      }
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} — ${item.subtitle}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  (IconData, Color, Color) _styleFor(
    BuildContext context,
    LearningActivityType type,
  ) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;
    return switch (type) {
      LearningActivityType.wordStudied => (
          Icons.school_rounded,
          colors.primary,
          colors.primaryContainer,
        ),
      LearningActivityType.translation => (
          Icons.translate_rounded,
          colors.secondary,
          colors.secondaryContainer,
        ),
      LearningActivityType.quiz => (
          Icons.quiz_rounded,
          custom.success,
          custom.successContainer,
        ),
      LearningActivityType.flashcards => (
          Icons.style_rounded,
          custom.info,
          custom.infoContainer,
        ),
      LearningActivityType.fillBlanks => (
          Icons.edit_note_rounded,
          custom.warning,
          custom.warningContainer,
        ),
      LearningActivityType.wordMatch => (
          Icons.compare_arrows_rounded,
          colors.primary,
          colors.primaryContainer,
        ),
      LearningActivityType.sentencePractice => (
          Icons.forum_rounded,
          colors.secondary,
          colors.secondaryContainer,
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
        final history = widget.controller.learningHistory;
        final wordsCount = history
            .where((e) => e.type == LearningActivityType.wordStudied)
            .length;
        final translationsCount = history
            .where((e) => e.type == LearningActivityType.translation)
            .length;
        final activitiesCount =
            history.where((e) => e.type.isCompletedActivity).length;

        final normalizedQuery = _query.trim().toLowerCase();
        final filtered = history.where((item) {
          final matchesFilter = switch (_filter) {
            _HistoryFilter.all => true,
            _HistoryFilter.words =>
              item.type == LearningActivityType.wordStudied,
            _HistoryFilter.translations =>
              item.type == LearningActivityType.translation,
            _HistoryFilter.activities => item.type.isCompletedActivity,
          };
          final matchesQuery = normalizedQuery.isEmpty ||
              item.title.toLowerCase().contains(normalizedQuery) ||
              item.subtitle.toLowerCase().contains(normalizedQuery) ||
              item.type.label.toLowerCase().contains(normalizedQuery);
          return matchesFilter && matchesQuery;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learning History · கற்றல் வரலாறு'),
            actions: [
              if (history.isNotEmpty)
                IconButton(
                  tooltip: 'Clear learning history',
                  onPressed: _confirmClearAll,
                  icon: Icon(
                    Icons.delete_sweep_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              if (history.isNotEmpty) AppSpacing.hGapXs,
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: history.isEmpty
                    ? Padding(
                        padding: AppSpacing.screenPadding,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: AppSpacing.borderXl,
                              ),
                              child: Icon(
                                Icons.history_rounded,
                                size: 36,
                                color: colors.primary,
                              ),
                            ),
                            AppSpacing.gapMd,
                            Text(
                              'No learning history yet',
                              style: theme.textTheme.headlineSmall,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Words you study, translations you search, and completed quizzes or practice rounds will appear here.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : CustomScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          // Summary counts row
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _HistorySummaryPill(
                                      label: 'Words',
                                      count: wordsCount,
                                      color: colors.primary,
                                    ),
                                  ),
                                  AppSpacing.hGapXs,
                                  Expanded(
                                    child: _HistorySummaryPill(
                                      label: 'Translations',
                                      count: translationsCount,
                                      color: colors.secondary,
                                    ),
                                  ),
                                  AppSpacing.hGapXs,
                                  Expanded(
                                    child: _HistorySummaryPill(
                                      label: 'Activities',
                                      count: activitiesCount,
                                      color: custom.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Search bar
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              0,
                              AppSpacing.lg,
                              AppSpacing.xs,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) =>
                                    setState(() => _query = value),
                                decoration: InputDecoration(
                                  hintText: 'Search history...',
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: colors.primary,
                                  ),
                                  suffixIcon: _query.isNotEmpty
                                      ? IconButton(
                                          tooltip: 'Clear history search',
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _query = '');
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        )
                                      : null,
                                  border: OutlineInputBorder(
                                    borderRadius: AppSpacing.borderPill,
                                    borderSide:
                                        BorderSide(color: custom.cardBorder),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: AppSpacing.borderPill,
                                    borderSide:
                                        BorderSide(color: custom.cardBorder),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Filter chips
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.xxs,
                              AppSpacing.lg,
                              AppSpacing.xs,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  ChoiceChip(
                                    label: Text('All (${history.length})'),
                                    selected: _filter == _HistoryFilter.all,
                                    onSelected: (_) => setState(
                                      () => _filter = _HistoryFilter.all,
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text('Words ($wordsCount)'),
                                    selected: _filter == _HistoryFilter.words,
                                    onSelected: (_) => setState(
                                      () => _filter = _HistoryFilter.words,
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(
                                      'Translations ($translationsCount)',
                                    ),
                                    selected:
                                        _filter == _HistoryFilter.translations,
                                    onSelected: (_) => setState(
                                      () =>
                                          _filter = _HistoryFilter.translations,
                                    ),
                                  ),
                                  ChoiceChip(
                                    label:
                                        Text('Activities ($activitiesCount)'),
                                    selected:
                                        _filter == _HistoryFilter.activities,
                                    onSelected: (_) => setState(
                                      () => _filter = _HistoryFilter.activities,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Results or empty filter
                          if (filtered.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Padding(
                                  padding: AppSpacing.screenPadding,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'No history entries match your filter.',
                                        style: theme.textTheme.bodyMedium,
                                        textAlign: TextAlign.center,
                                      ),
                                      AppSpacing.gapSm,
                                      TextButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _query = '';
                                            _filter = _HistoryFilter.all;
                                          });
                                        },
                                        child: const Text('Reset Filters'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          else
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.xs,
                                AppSpacing.lg,
                                AppSpacing.xl,
                              ),
                              sliver: SliverList.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => AppSpacing.gapXs,
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  final (icon, accent, bg) =
                                      _styleFor(context, item.type);

                                  return TransliaCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.sm,
                                    ),
                                    onTap: () => _revisitItem(item),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: bg,
                                            borderRadius: AppSpacing.borderSm,
                                          ),
                                          child: Icon(
                                            icon,
                                            color: accent,
                                            size: 20,
                                          ),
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
                                                    item.title,
                                                    style: AppTypography.tamil(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      height: 1.35,
                                                      color: colors.onSurface,
                                                    ),
                                                  ),
                                                  LanguageBadge(
                                                    label: item.type.label,
                                                    backgroundColor: bg,
                                                    foregroundColor: accent,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.subtitle,
                                                style: AppTypography.tamil(
                                                  fontSize: 12.5,
                                                  height: 1.4,
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.detail == null
                                                    ? item.formattedTime()
                                                    : '${item.detail} · ${item.formattedTime()}',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(fontSize: 11),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip:
                                              'Remove ${item.title} from history',
                                          onPressed: () => widget.controller
                                              .removeHistoryEntry(item.id),
                                          icon: Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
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

class _HistorySummaryPill extends StatelessWidget {
  const _HistorySummaryPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransliaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
