import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'practice_screen.dart';
import 'word_detail_screen.dart';

enum _SavedSortOrder { defaultOrder, alphabetical, category }

enum _SavedReviewFilter { all, toReview, learned }

extension _SavedSortOrderX on _SavedSortOrder {
  String get label => switch (this) {
        _SavedSortOrder.defaultOrder => 'Default',
        _SavedSortOrder.alphabetical => 'A–Z',
        _SavedSortOrder.category => 'Category',
      };
}

/// Dedicated Saved Words screen where users can search, filter by level or
/// review status, sort, listen to pronunciation, revisit favorites via
/// flashcards/quiz, remove with Undo, and clear all bookmarked vocabulary.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    this.onBrowseDictionary,
  });

  final LearningController controller;
  final VoidCallback? onBrowseDictionary;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _searchController = TextEditingController();
  late final PronunciationController _pronunciation;
  String _query = '';
  VocabularyLevel? _selectedLevel;
  _SavedReviewFilter _reviewFilter = _SavedReviewFilter.all;
  _SavedSortOrder _sortOrder = _SavedSortOrder.defaultOrder;

  @override
  void initState() {
    super.initState();
    _pronunciation = PronunciationController();
  }

  @override
  void dispose() {
    _pronunciation.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _removeWithUndo(DictionaryEntry entry) async {
    await widget.controller.removeBookmark(entry.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Removed “${entry.english} · ${entry.tamil}” from Saved',
          ),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.addBookmark(entry.id),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll(int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all saved words?'),
        content: Text(
          'This will remove all $count bookmarked words from your Saved list.',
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
      await widget.controller.clearBookmarks();
      if (mounted) {
        setState(() {
          _query = '';
          _selectedLevel = null;
          _reviewFilter = _SavedReviewFilter.all;
          _sortOrder = _SavedSortOrder.defaultOrder;
          _searchController.clear();
        });
      }
    }
  }

  void _openWordDetail(DictionaryEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          controller: widget.controller,
          entry: entry,
        ),
      ),
    );
  }

  void _reviewSavedWords(List<DictionaryEntry> entries) {
    if (entries.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(
          controller: widget.controller,
          customEntries: entries,
          title: 'Review Saved · மீள்பார்வை',
        ),
      ),
    );
  }

  List<DictionaryEntry> _applyFiltersAndSort(List<DictionaryEntry> saved) {
    final filtered = saved.where((entry) {
      final matchesLevel =
          _selectedLevel == null || entry.level == _selectedLevel;
      final isLearned = widget.controller.isLearned(entry.id);
      final matchesReview = switch (_reviewFilter) {
        _SavedReviewFilter.all => true,
        _SavedReviewFilter.toReview => !isLearned,
        _SavedReviewFilter.learned => isLearned,
      };
      final matchesSearch =
          _query.trim().isEmpty || entry.matchesQuery(_query);
      return matchesLevel && matchesReview && matchesSearch;
    }).toList();

    switch (_sortOrder) {
      case _SavedSortOrder.defaultOrder:
        break;
      case _SavedSortOrder.alphabetical:
        filtered.sort(
          (a, b) => a.english.toLowerCase().compareTo(b.english.toLowerCase()),
        );
      case _SavedSortOrder.category:
        filtered.sort((a, b) {
          final byCategory = a.category.compareTo(b.category);
          return byCategory != 0
              ? byCategory
              : a.english.toLowerCase().compareTo(b.english.toLowerCase());
        });
    }
    return filtered;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedLevel = null;
      _reviewFilter = _SavedReviewFilter.all;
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
        final direction = widget.controller.direction;
        final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;
        final saved = widget.controller.bookmarkedEntries;
        final learnedSavedCount =
            saved.where((e) => widget.controller.isLearned(e.id)).length;
        final toReviewCount = saved.length - learnedSavedCount;
        final reviewProgress =
            saved.isEmpty ? 0.0 : learnedSavedCount / saved.length;
        final filtered = _applyFiltersAndSort(saved);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved · சேமிப்பு'),
            actions: [
              Padding(
                padding: EdgeInsets.only(
                  right: saved.isEmpty ? AppSpacing.md : AppSpacing.xxs,
                ),
                child: Center(
                  child: LanguageBadge(label: '${saved.length} saved'),
                ),
              ),
              if (saved.isNotEmpty) ...[
                PopupMenuButton<_SavedSortOrder>(
                  tooltip: 'Sort saved words',
                  initialValue: _sortOrder,
                  onSelected: (order) => setState(() => _sortOrder = order),
                  icon: const Icon(Icons.sort_rounded),
                  itemBuilder: (context) => _SavedSortOrder.values
                      .map(
                        (order) => PopupMenuItem<_SavedSortOrder>(
                          value: order,
                          child: Row(
                            children: [
                              Icon(
                                _sortOrder == order
                                    ? Icons.check_rounded
                                    : Icons.sort_rounded,
                                size: 18,
                                color: _sortOrder == order
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              AppSpacing.hGapXs,
                              Text('Sort: ${order.label}'),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                IconButton(
                  tooltip: 'Clear all saved words',
                  onPressed: () => _confirmClearAll(saved.length),
                  icon: Icon(
                    Icons.delete_sweep_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.hGapXs,
              ],
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: saved.isEmpty
                    ? Padding(
                        padding: AppSpacing.screenPadding,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: colors.secondaryContainer,
                                borderRadius: AppSpacing.borderXl,
                              ),
                              child: Icon(
                                Icons.bookmark_border_rounded,
                                size: 36,
                                color: colors.secondary,
                              ),
                            ),
                            AppSpacing.gapMd,
                            Text(
                              'No saved words yet',
                              style: theme.textTheme.headlineSmall,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Bookmark words from Home, Dictionary, or Search to review them offline anytime.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            if (widget.onBrowseDictionary != null) ...[
                              AppSpacing.gapLg,
                              TransliaButton(
                                label: 'Browse Dictionary',
                                icon: Icons.menu_book_rounded,
                                onPressed: widget.onBrowseDictionary,
                              ),
                            ],
                          ],
                        ),
                      )
                    : CustomScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          // Summary & Revisit Banner
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: TransliaCard(
                                variant: TransliaCardVariant.filled,
                                padding: AppSpacing.compactCardPadding,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Revisit Favorites · மீள்பார்வை',
                                                style: AppTypography.tamil(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.35,
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '$learnedSavedCount learned · $toReviewCount to review',
                                                style:
                                                    theme.textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        AppSpacing.hGapXs,
                                        FilledButton.tonalIcon(
                                          onPressed: () =>
                                              _reviewSavedWords(filtered.isNotEmpty ? filtered : saved),
                                          icon: const Icon(
                                            Icons.style_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Review'),
                                        ),
                                      ],
                                    ),
                                    AppSpacing.gapSm,
                                    ClipRRect(
                                      borderRadius: AppSpacing.borderPill,
                                      child: LinearProgressIndicator(
                                        value: reviewProgress,
                                        minHeight: 6,
                                        backgroundColor:
                                            colors.surfaceContainerHigh,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          colors.secondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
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
                                  hintText:
                                      'Search saved Tamil or English words...',
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: colors.primary,
                                  ),
                                  suffixIcon: _query.isNotEmpty
                                      ? IconButton(
                                          tooltip: 'Clear saved filter',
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
                          // Review status filter chips
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 44,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                children: [
                                  ChoiceChip(
                                    label: Text('All (${saved.length})'),
                                    selected:
                                        _reviewFilter == _SavedReviewFilter.all,
                                    onSelected: (_) => setState(
                                      () => _reviewFilter =
                                          _SavedReviewFilter.all,
                                    ),
                                  ),
                                  AppSpacing.hGapXs,
                                  ChoiceChip(
                                    label: Text('To Review ($toReviewCount)'),
                                    selected: _reviewFilter ==
                                        _SavedReviewFilter.toReview,
                                    onSelected: (_) => setState(
                                      () => _reviewFilter =
                                          _SavedReviewFilter.toReview,
                                    ),
                                  ),
                                  AppSpacing.hGapXs,
                                  ChoiceChip(
                                    label:
                                        Text('Learned ($learnedSavedCount)'),
                                    selected: _reviewFilter ==
                                        _SavedReviewFilter.learned,
                                    onSelected: (_) => setState(
                                      () => _reviewFilter =
                                          _SavedReviewFilter.learned,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Level filter chips
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 44,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                children: [
                                  ChoiceChip(
                                    label: const Text('All'),
                                    selected: _selectedLevel == null,
                                    onSelected: (_) =>
                                        setState(() => _selectedLevel = null),
                                  ),
                                  ...VocabularyLevel.values.map(
                                    (level) => Padding(
                                      padding: const EdgeInsets.only(
                                        left: AppSpacing.xs,
                                      ),
                                      child: ChoiceChip(
                                        label: Text(level.label),
                                        selected: _selectedLevel == level,
                                        onSelected: (_) => setState(
                                          () => _selectedLevel = level,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_sortOrder != _SavedSortOrder.defaultOrder)
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.xxs,
                                AppSpacing.lg,
                                AppSpacing.xxs,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Text(
                                  'Sorted by ${_sortOrder.label}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ),
                          // Filtered list or empty-filter message
                          if (filtered.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Padding(
                                  padding: AppSpacing.screenPadding,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.search_off_rounded,
                                        size: 36,
                                        color: colors.onSurfaceVariant,
                                      ),
                                      AppSpacing.gapXs,
                                      Text(
                                        'No saved words match your filter.',
                                        style: theme.textTheme.bodyMedium,
                                        textAlign: TextAlign.center,
                                      ),
                                      AppSpacing.gapSm,
                                      TextButton(
                                        onPressed: _resetFilters,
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
                                  final entry = filtered[index];
                                  final learned =
                                      widget.controller.isLearned(entry.id);

                                  return Dismissible(
                                    key: ValueKey<String>(
                                      'saved_${entry.id}',
                                    ),
                                    direction: DismissDirection.endToStart,
                                    onDismissed: (_) => _removeWithUndo(entry),
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(
                                        right: AppSpacing.lg,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.errorContainer,
                                        borderRadius: AppSpacing.borderMd,
                                      ),
                                      child: Icon(
                                        Icons.bookmark_remove_rounded,
                                        color: colors.error,
                                      ),
                                    ),
                                    child: TransliaCard(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.sm,
                                      ),
                                      onTap: () => _openWordDetail(entry),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Wrap(
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.center,
                                                  spacing: AppSpacing.xs,
                                                  runSpacing: AppSpacing.xxs,
                                                  children: [
                                                    Text(
                                                      isTamilPrimary
                                                          ? entry.tamil
                                                          : entry.english,
                                                      style: isTamilPrimary
                                                          ? AppTypography.tamil(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              height: 1.35,
                                                              color: colors
                                                                  .onSurface,
                                                            )
                                                          : theme.textTheme
                                                              .titleSmall,
                                                    ),
                                                    Text(
                                                      isTamilPrimary
                                                          ? entry.english
                                                          : entry.tamil,
                                                      style: isTamilPrimary
                                                          ? theme.textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                              color: colors
                                                                  .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            )
                                                          : AppTypography.tamil(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              height: 1.35,
                                                              color: colors
                                                                  .primary,
                                                            ),
                                                    ),
                                                    LanguageBadge(
                                                      label: entry.level.label,
                                                    ),
                                                    LanguageBadge(
                                                      label: entry.category,
                                                      backgroundColor: colors
                                                          .surfaceContainerHigh,
                                                      foregroundColor: colors
                                                          .onSurfaceVariant,
                                                    ),
                                                    if (learned)
                                                      Icon(
                                                        Icons
                                                            .check_circle_rounded,
                                                        size: 16,
                                                        color: custom.success,
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  isTamilPrimary
                                                      ? entry.meaningEn
                                                      : entry.meaningTa,
                                                  style: isTamilPrimary
                                                      ? theme
                                                          .textTheme.bodySmall
                                                      : AppTypography.tamil(
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          height: 1.4,
                                                          color: colors
                                                              .onSurfaceVariant,
                                                        ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          PronunciationIconButton(
                                            controller: _pronunciation,
                                            audioKey: 'saved_${entry.id}',
                                            text: isTamilPrimary
                                                ? entry.tamil
                                                : entry.english,
                                            language: isTamilPrimary
                                                ? PronunciationLanguage.tamil
                                                : PronunciationLanguage.english,
                                            size: 36,
                                          ),
                                          IconButton(
                                            tooltip: 'Remove bookmark',
                                            onPressed: () =>
                                                _removeWithUndo(entry),
                                            icon: Icon(
                                              Icons.bookmark_rounded,
                                              color: colors.tertiary,
                                            ),
                                          ),
                                        ],
                                      ),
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
