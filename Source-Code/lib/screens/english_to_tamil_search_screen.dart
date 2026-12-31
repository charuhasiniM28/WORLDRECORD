import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'word_detail_screen.dart';

/// Dedicated English-to-Tamil dictionary search screen where users enter
/// English words (or definition keywords) and view rich Tamil meanings.
class EnglishToTamilSearchScreen extends StatefulWidget {
  const EnglishToTamilSearchScreen({
    super.key,
    required this.controller,
    this.initialQuery = '',
  });

  final LearningController controller;
  final String initialQuery;

  @override
  State<EnglishToTamilSearchScreen> createState() =>
      _EnglishToTamilSearchScreenState();
}

class _EnglishToTamilSearchScreenState
    extends State<EnglishToTamilSearchScreen> {
  late final TextEditingController _searchController;
  late final PronunciationController _pronunciation;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery.trim();
    _searchController = TextEditingController(text: _query);
    _pronunciation = PronunciationController();
  }

  @override
  void dispose() {
    _pronunciation.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool record = false}) {
    final trimmed = value.trim();
    setState(() {
      _query = trimmed;
      _searchController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    });
    if (record && trimmed.isNotEmpty) {
      widget.controller.recordEnglishSearch(trimmed);
    }
  }

  void _clear() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final results = widget.controller.searchEnglishToTamil(_query);
        final suggestions = widget.controller.entries.take(8).toList();
        final recent = widget.controller.recentEnglishSearches;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('English → Tamil'),
                Text(
                  'ஆங்கிலம் → தமிழ் அகராதி',
                  style: AppTypography.tamil(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    // Hero search card
                    TransliaCard(
                      variant: TransliaCardVariant.filled,
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: const [
                              LanguageBadge(label: 'EN'),
                              LanguageBadge(label: 'தமிழ் பொருள்', isTamil: true),
                            ],
                          ),
                          AppSpacing.gapSm,
                          Text(
                            'Enter an English word to find its Tamil meaning',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Search by English word (Serenity, Bridge, Light) or a definition keyword.',
                            style: theme.textTheme.bodySmall,
                          ),
                          AppSpacing.gapSm,
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  textInputAction: TextInputAction.search,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                  onSubmitted: (value) =>
                                      _applyQuery(value, record: true),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. Serenity, Light, Courage...',
                                    hintStyle: theme.textTheme.bodyMedium
                                        ?.copyWith(color: custom.mutedText),
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      color: colors.primary,
                                    ),
                                    suffixIcon: _query.isNotEmpty
                                        ? IconButton(
                                            tooltip: 'Clear English search',
                                            onPressed: _clear,
                                            icon: const Icon(
                                              Icons.close_rounded,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                              AppSpacing.hGapXs,
                              TransliaButton(
                                label: 'Find',
                                icon: Icons.translate_rounded,
                                onPressed: () =>
                                    _applyQuery(_query, record: true),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,
                    // Recent English searches
                    if (recent.isNotEmpty && _query.isEmpty) ...[
                      SectionHeader(
                        title: 'Recent Searches',
                        subtitle: 'Tap to search again',
                        trailing: TextButton(
                          onPressed:
                              widget.controller.clearRecentEnglishSearches,
                          child: const Text('Clear'),
                        ),
                      ),
                      AppSpacing.gapXs,
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: recent
                            .map(
                              (term) => ActionChip(
                                avatar: Icon(
                                  Icons.history_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                label: Text(term),
                                onPressed: () =>
                                    _applyQuery(term, record: true),
                              ),
                            )
                            .toList(),
                      ),
                      AppSpacing.gapLg,
                    ],
                    // Quick English suggestions when query is empty
                    if (_query.isEmpty) ...[
                      const SectionHeader(
                        title: 'Quick English Words',
                        subtitle: 'Tap any word to see its Tamil meaning',
                      ),
                      AppSpacing.gapSm,
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: suggestions
                            .map(
                              (entry) => ActionChip(
                                label: Text(
                                  entry.english,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                                onPressed: () =>
                                    _applyQuery(entry.english, record: true),
                              ),
                            )
                            .toList(),
                      ),
                    ] else if (results.isEmpty) ...[
                      TransliaCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: colors.onSurfaceVariant,
                            ),
                            AppSpacing.gapSm,
                            Text(
                              'No Tamil meaning found',
                              style: theme.textTheme.titleMedium,
                            ),
                            AppSpacing.gapXxs,
                            Text(
                              '“$_query” is not in the offline dictionary yet. Try a word like Serenity, Bridge, or Light.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            AppSpacing.gapMd,
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: suggestions
                                  .take(4)
                                  .map(
                                    (entry) => ActionChip(
                                      label: Text(
                                        entry.english,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      onPressed: () => _applyQuery(
                                        entry.english,
                                        record: true,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      SectionHeader(
                        title:
                            '${results.length} Tamil ${results.length == 1 ? 'meaning' : 'meanings'}',
                        subtitle: 'Results for “$_query”',
                      ),
                      AppSpacing.gapSm,
                      ...results.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _EnglishResultCard(
                            entry: entry,
                            pronunciation: _pronunciation,
                            isBookmarked:
                                widget.controller.isBookmarked(entry.id),
                            isLearned: widget.controller.isLearned(entry.id),
                            onToggleBookmark: () =>
                                widget.controller.toggleBookmark(entry.id),
                            onToggleLearned: () =>
                                widget.controller.toggleLearned(entry.id),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WordDetailScreen(
                                  controller: widget.controller,
                                  entry: entry,
                                ),
                              ),
                            ),
                          ),
                        ),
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

class _EnglishResultCard extends StatelessWidget {
  const _EnglishResultCard({
    required this.entry,
    required this.pronunciation,
    required this.isBookmarked,
    required this.isLearned,
    required this.onToggleBookmark,
    required this.onToggleLearned,
    required this.onTap,
  });

  final DictionaryEntry entry;
  final PronunciationController pronunciation;
  final bool isBookmarked;
  final bool isLearned;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleLearned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return TransliaCard(
      variant: TransliaCardVariant.elevated,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Text(
                      entry.english,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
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
                audioKey: 'en_search_en_${entry.id}',
                text: entry.english,
                language: PronunciationLanguage.english,
                size: 36,
              ),
              AppSpacing.hGapXxs,
              PronunciationIconButton(
                controller: pronunciation,
                audioKey: 'en_search_ta_${entry.id}',
                text: entry.tamil,
                language: PronunciationLanguage.tamil,
                size: 36,
              ),
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
                onPressed: onToggleBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color:
                      isBookmarked ? colors.tertiary : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          AppSpacing.gapXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                entry.tamil,
                style: AppTypography.tamil(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: colors.onSurface,
                ),
              ),
              LanguageBadge(label: entry.partOfSpeech),
              LanguageBadge(label: entry.category),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            entry.meaningTa,
            style: AppTypography.tamil(
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: colors.onSurface,
            ),
          ),
          AppSpacing.gapSm,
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
                  '“${entry.exampleEn}”',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '“${entry.exampleTa}”',
                  style: AppTypography.tamil(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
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
              TransliaButton(
                label: isLearned ? 'Learned' : 'Mark Learned',
                icon: isLearned
                    ? Icons.check_circle_rounded
                    : Icons.school_outlined,
                size: TransliaButtonSize.small,
                variant: isLearned
                    ? TransliaButtonVariant.secondary
                    : TransliaButtonVariant.outlined,
                onPressed: onToggleLearned,
              ),
              const Spacer(),
              if (isLearned)
                Icon(Icons.verified_rounded, size: 18, color: custom.success),
            ],
          ),
        ],
      ),
    );
  }
}
