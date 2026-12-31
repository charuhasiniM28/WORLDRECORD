import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'word_detail_screen.dart';

/// Displays all bookmarked Tamil–English words with quick remove and detail view.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    this.onBrowseDictionary,
  });

  final LearningController controller;
  final VoidCallback? onBrowseDictionary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final direction = controller.direction;
        final isTamilPrimary = direction == LanguageDirection.tamilToEnglish;
        final saved = controller.entries
            .where((entry) => controller.isBookmarked(entry.id))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved · சேமிப்பு'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Center(
                  child: LanguageBadge(label: '${saved.length} saved'),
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
                              'Bookmark words from Home or Dictionary to review them offline anytime.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            if (onBrowseDictionary != null) ...[
                              AppSpacing.gapLg,
                              TransliaButton(
                                label: 'Browse Dictionary',
                                icon: Icons.menu_book_rounded,
                                onPressed: onBrowseDictionary,
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: AppSpacing.screenPadding,
                        itemCount: saved.length,
                        separatorBuilder: (_, _) => AppSpacing.gapXs,
                        itemBuilder: (context, index) {
                          final entry = saved[index];
                          final learned = controller.isLearned(entry.id);

                          return TransliaCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WordDetailScreen(
                                  controller: controller,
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
                                IconButton(
                                  tooltip: 'Remove bookmark',
                                  onPressed: () =>
                                      controller.toggleBookmark(entry.id),
                                  icon: Icon(
                                    Icons.bookmark_rounded,
                                    color: colors.tertiary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
