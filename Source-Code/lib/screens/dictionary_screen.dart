import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'english_to_tamil_search_screen.dart';
import 'tamil_to_english_search_screen.dart';
import 'word_detail_screen.dart';

/// Browseable, filterable Tamil–English dictionary catalog with search,
/// language direction toggle, and category filter chips.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key, required this.controller});

  final LearningController controller;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';
  VocabularyLevel? _selectedLevel;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        final categories = <String>[
          'All',
          ...widget.controller.entries.map((e) => e.category).toSet(),
        ];

        final filtered = widget.controller.entries.where((entry) {
          final matchesCategory = _selectedCategory == 'All' ||
              entry.category == _selectedCategory;
          final matchesLevel =
              _selectedLevel == null || entry.level == _selectedLevel;
          final matchesSearch =
              _query.trim().isEmpty || entry.matchesQuery(_query);
          return matchesCategory && matchesLevel && matchesSearch;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dictionary · அகராதி'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ActionChip(
                  avatar: Icon(
                    Icons.swap_horiz_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                  label: Text(direction.shortLabel),
                  onPressed: () {
                    widget.controller.setDirection(
                      isTamilPrimary
                          ? LanguageDirection.englishToTamil
                          : LanguageDirection.tamilToEnglish,
                    );
                  },
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: direction.searchHint,
                          prefixIcon:
                              Icon(Icons.search_rounded, color: colors.primary),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear dictionary search',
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
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            ActionChip(
                              avatar: Icon(
                                Icons.search_rounded,
                                size: 16,
                                color: colors.primary,
                              ),
                              label: const Text('EN → Tamil'),
                              tooltip: 'English to Tamil search',
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => EnglishToTamilSearchScreen(
                                      controller: widget.controller,
                                    ),
                                  ),
                                );
                              },
                            ),
                            ActionChip(
                              avatar: Icon(
                                Icons.translate_rounded,
                                size: 16,
                                color: colors.secondary,
                              ),
                              label: const Text('TA → EN'),
                              tooltip: 'Tamil to English search',
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => TamilToEnglishSearchScreen(
                                      controller: widget.controller,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        children: [
                          ChoiceChip(
                            label: const Text('All Levels'),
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
                                onSelected: (_) =>
                                    setState(() => _selectedLevel = level),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXxs,
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => AppSpacing.hGapXs,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final selected = category == _selectedCategory;
                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                          );
                        },
                      ),
                    ),
                    AppSpacing.gapSm,
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: AppSpacing.screenPadding,
                                child: Text(
                                  'No dictionary words match your filter.',
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                0,
                                AppSpacing.lg,
                                AppSpacing.xl,
                              ),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => AppSpacing.gapXs,
                              itemBuilder: (context, index) {
                                final entry = filtered[index];
                                final bookmarked =
                                    widget.controller.isBookmarked(entry.id);
                                final learned =
                                    widget.controller.isLearned(entry.id);

                                return TransliaCard(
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
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          height: 1.35,
                                                          color:
                                                              colors.onSurface,
                                                        )
                                                      : theme
                                                          .textTheme.titleSmall,
                                                ),
                                                Text(
                                                  isTamilPrimary
                                                      ? entry.english
                                                      : entry.tamil,
                                                  style: isTamilPrimary
                                                      ? theme
                                                          .textTheme.bodyMedium
                                                          ?.copyWith(
                                                          color: colors.primary,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        )
                                                      : AppTypography.tamil(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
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
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      height: 1.4,
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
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
