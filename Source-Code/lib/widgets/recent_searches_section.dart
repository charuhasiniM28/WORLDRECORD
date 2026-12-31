import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../models/recent_search.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'section_header.dart';
import 'translia_card.dart';

/// Displays previously searched Tamil and English words with instant quick
/// access, direction badges, matched translation previews, and clear/remove
/// controls.
class RecentSearchesSection extends StatelessWidget {
  const RecentSearchesSection({
    super.key,
    required this.controller,
    required this.onSelectItem,
    this.maxVisible = 6,
  });

  final LearningController controller;
  final ValueChanged<RecentSearchItem> onSelectItem;
  final int maxVisible;

  DictionaryEntry? _findExactMatch(RecentSearchItem item) {
    final lower = item.query.trim().toLowerCase();
    for (final entry in controller.entries) {
      if (entry.english.toLowerCase() == lower ||
          entry.tamil.toLowerCase() == lower) {
        return entry;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = controller.recentSearches.take(maxVisible).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent Searches',
          subtitle: 'சமீபத்திய தேடல்கள் · Quick access to past words',
          trailing: items.isNotEmpty
              ? TextButton(
                  onPressed: controller.clearAllRecentSearches,
                  child: const Text('Clear All'),
                )
              : null,
        ),
        AppSpacing.gapSm,
        if (items.isEmpty)
          TransliaCard(
            variant: TransliaCardVariant.filled,
            padding: AppSpacing.compactCardPadding,
            child: Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
                AppSpacing.hGapSm,
                Expanded(
                  child: Text(
                    'No recent searches yet. Search an English or Tamil word for quick access here.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          ...items.map((item) {
            final match = _findExactMatch(item);
            final isTamil = item.isTamil;
            final preview = match == null
                ? (isTamil
                    ? 'Tap to search English meaning'
                    : 'Tap to search Tamil meaning')
                : (isTamil ? match.english : match.tamil);

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: TransliaCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                onTap: () => onSelectItem(item),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isTamil
                            ? colors.secondaryContainer
                            : colors.primaryContainer,
                        borderRadius: AppSpacing.borderSm,
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        size: 18,
                        color: isTamil ? colors.secondary : colors.primary,
                      ),
                    ),
                    AppSpacing.hGapSm,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                item.query,
                                style: isTamil
                                    ? AppTypography.tamil(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35,
                                        color: colors.onSurface,
                                      )
                                    : theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                              ),
                              LanguageBadge(
                                label: item.direction.shortLabel,
                                backgroundColor: isTamil
                                    ? colors.secondaryContainer
                                    : colors.primaryContainer,
                                foregroundColor: isTamil
                                    ? colors.secondary
                                    : colors.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            preview,
                            style: !isTamil && match != null
                                ? AppTypography.tamil(
                                    fontSize: 12.5,
                                    height: 1.4,
                                    color: colors.onSurfaceVariant,
                                  )
                                : theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${item.query} from recent searches',
                      onPressed: () => controller.removeRecentSearch(item),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
