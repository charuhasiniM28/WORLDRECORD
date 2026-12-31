import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/vocabulary_category.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'word_detail_screen.dart';

/// Displays all vocabulary entries belonging to a selected [VocabularyCategory]
/// with progress summary, search, pronunciation playback, and detail access.
class CategoryWordsScreen extends StatefulWidget {
  const CategoryWordsScreen({
    super.key,
    required this.controller,
    required this.category,
  });

  final LearningController controller;
  final VocabularyCategory category;

  @override
  State<CategoryWordsScreen> createState() => _CategoryWordsScreenState();
}

class _CategoryWordsScreenState extends State<CategoryWordsScreen> {
  final _searchController = TextEditingController();
  late final PronunciationController _pronunciation;
  String _query = '';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final category = widget.category;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final direction = widget.controller.direction;
        final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;
        final allCategoryWords = widget.controller.entries
            .where((entry) => entry.category == category.title)
            .toList();
        final learnedCount = allCategoryWords
            .where((entry) => widget.controller.isLearned(entry.id))
            .length;
        final progress = allCategoryWords.isEmpty
            ? 0.0
            : learnedCount / allCategoryWords.length;

        final filtered = _query.trim().isEmpty
            ? allCategoryWords
            : allCategoryWords
                .where((entry) => entry.matchesQuery(_query))
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.title),
                Text(
                  category.titleTa,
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
                    TransliaCard(
                      variant: TransliaCardVariant.filled,
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              LanguageBadge(
                                label:
                                    '${allCategoryWords.length} ${allCategoryWords.length == 1 ? 'word' : 'words'}',
                              ),
                              LanguageBadge(
                                label: category.titleTa,
                                isTamil: true,
                              ),
                            ],
                          ),
                          AppSpacing.gapXs,
                          Text(
                            category.description,
                            style: theme.textTheme.bodyMedium,
                          ),
                          AppSpacing.gapSm,
                          ClipRRect(
                            borderRadius: AppSpacing.borderPill,
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: colors.surfaceContainerHigh,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(colors.primary),
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Text(
                            '$learnedCount of ${allCategoryWords.length} words learned',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapMd,
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Filter ${category.title} words...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colors.primary,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear filter',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.borderPill,
                          borderSide: BorderSide(color: custom.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppSpacing.borderPill,
                          borderSide: BorderSide(color: custom.cardBorder),
                        ),
                      ),
                    ),
                    AppSpacing.gapMd,
                    if (filtered.isEmpty)
                      TransliaCard(
                        padding: AppSpacing.cardPadding,
                        child: Text(
                          'No words found in ${category.title} for “$_query”.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ...filtered.map((entry) {
                        final bookmarked =
                            widget.controller.isBookmarked(entry.id);
                        final learned = widget.controller.isLearned(entry.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: TransliaCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WordDetailScreen(
                                  controller: widget.controller,
                                  entry: entry,
                                ),
                              ),
                            ),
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
                                        children: [
                                          Text(
                                            isTamilPrimary
                                                ? entry.tamil
                                                : entry.english,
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
                                            isTamilPrimary
                                                ? entry.english
                                                : entry.tamil,
                                            style: isTamilPrimary
                                                ? theme.textTheme.bodyMedium
                                                    ?.copyWith(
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
                                          if (learned)
                                            Icon(
                                              Icons.check_circle_rounded,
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
                                PronunciationIconButton(
                                  controller: _pronunciation,
                                  audioKey: 'cat_${category.id}_${entry.id}',
                                  text: isTamilPrimary
                                      ? entry.tamil
                                      : entry.english,
                                  language: isTamilPrimary
                                      ? PronunciationLanguage.tamil
                                      : PronunciationLanguage.english,
                                  size: 36,
                                ),
                                IconButton(
                                  tooltip: bookmarked
                                      ? 'Remove bookmark'
                                      : 'Bookmark word',
                                  onPressed: () => widget.controller
                                      .toggleBookmark(entry.id),
                                  icon: Icon(
                                    bookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    color: bookmarked
                                        ? colors.tertiary
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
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
