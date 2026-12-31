import 'package:material_ui/material_ui.dart';

import '../models/vocabulary_level.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'section_header.dart';
import 'translia_card.dart';

/// Displays Beginner, Intermediate, and Advanced vocabulary level cards with
/// bilingual titles, descriptions, word counts, and learned progress.
class VocabularyLevelsSection extends StatelessWidget {
  const VocabularyLevelsSection({
    super.key,
    required this.controller,
    required this.onSelectLevel,
  });

  final LearningController controller;
  final ValueChanged<VocabularyLevel> onSelectLevel;

  (IconData, Color, Color) _styleFor(
    BuildContext context,
    VocabularyLevel level,
  ) {
    final colors = Theme.of(context).colorScheme;
    final custom = context.transliaColors;
    return switch (level) {
      VocabularyLevel.beginner => (
          Icons.eco_outlined,
          custom.success,
          custom.successContainer,
        ),
      VocabularyLevel.intermediate => (
          Icons.trending_up_rounded,
          custom.info,
          custom.infoContainer,
        ),
      VocabularyLevel.advanced => (
          Icons.workspace_premium_outlined,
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
          title: 'Vocabulary Levels',
          subtitle: 'சொல் நிலைகள் · Beginner, Intermediate & Advanced',
        ),
        AppSpacing.gapSm,
        ...VocabularyLevel.values.map((level) {
          final words = controller.entries
              .where((entry) => entry.level == level)
              .toList();
          final learned = words
              .where((entry) => controller.isLearned(entry.id))
              .length;
          final progress = words.isEmpty ? 0.0 : learned / words.length;
          final (icon, accent, bg) = _styleFor(context, level);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: TransliaCard(
              padding: AppSpacing.compactCardPadding,
              onTap: () => onSelectLevel(level),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: AppSpacing.borderSm,
                        ),
                        child: Icon(icon, color: accent, size: 22),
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
                                  level.label,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                LanguageBadge(
                                  label: level.labelTa,
                                  isTamil: true,
                                  backgroundColor: bg,
                                  foregroundColor: accent,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              level.description,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.hGapXs,
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  ClipRRect(
                    borderRadius: AppSpacing.borderPill,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: colors.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                  AppSpacing.gapXxs,
                  Row(
                    children: [
                      Text(
                        '$learned / ${words.length} words learned',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AppSpacing.hGapSm,
                      Expanded(
                        child: Text(
                          level.descriptionTa,
                          style: AppTypography.tamil(
                            fontSize: 11,
                            height: 1.35,
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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
