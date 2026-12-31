import 'package:material_ui/material_ui.dart';

import '../models/vocabulary_category.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import 'section_header.dart';
import 'translia_card.dart';

/// Displays Translia's 7 curated bilingual vocabulary topic cards in a
/// responsive grid showing English/Tamil titles, word counts, and progress.
class VocabularyCategoriesSection extends StatelessWidget {
  const VocabularyCategoriesSection({
    super.key,
    required this.controller,
    required this.onSelectCategory,
    this.categories = VocabularyCategory.all,
  });

  final LearningController controller;
  final ValueChanged<VocabularyCategory> onSelectCategory;
  final List<VocabularyCategory> categories;

  (IconData, Color, Color) _styleFor(
    BuildContext context,
    String id,
  ) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;
    return switch (id) {
      'daily_life' => (
          Icons.wb_sunny_outlined,
          colors.primary,
          colors.primaryContainer,
        ),
      'education' => (
          Icons.school_outlined,
          colors.secondary,
          colors.secondaryContainer,
        ),
      'travel' => (
          Icons.flight_takeoff_rounded,
          custom.info,
          custom.infoContainer,
        ),
      'business' => (
          Icons.business_center_outlined,
          custom.warning,
          custom.warningContainer,
        ),
      'food' => (
          Icons.restaurant_rounded,
          custom.success,
          custom.successContainer,
        ),
      'technology' => (
          Icons.memory_rounded,
          colors.primary,
          colors.primaryContainer,
        ),
      'communication' => (
          Icons.forum_outlined,
          colors.secondary,
          colors.secondaryContainer,
        ),
      _ => (
          Icons.category_outlined,
          colors.primary,
          colors.primaryContainer,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Vocabulary Categories',
          subtitle: 'சொல் வகைகள் · Learn words by everyday topic',
        ),
        AppSpacing.gapSm,
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = AppSpacing.sm;
            final columns = constraints.maxWidth >= 560 ? 3 : 2;
            final cardWidth =
                (constraints.maxWidth - (spacing * (columns - 1))) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: categories.map((category) {
                final words = controller.entries
                    .where((entry) => entry.category == category.title)
                    .toList();
                final learned = words
                    .where((entry) => controller.isLearned(entry.id))
                    .length;
                final (icon, accent, bg) = _styleFor(context, category.id);

                return SizedBox(
                  width: cardWidth,
                  child: TransliaCard(
                    padding: AppSpacing.compactCardPadding,
                    onTap: () => onSelectCategory(category),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: AppSpacing.borderSm,
                              ),
                              child: Icon(icon, color: accent, size: 20),
                            ),
                            const Spacer(),
                            Text(
                              '${words.length}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Text(
                          category.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          category.titleTa,
                          style: AppTypography.tamil(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        AppSpacing.gapXs,
                        Text(
                          '$learned / ${words.length} learned',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
