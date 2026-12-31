import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'translia_button.dart';

/// Opens the shared bilingual word detail bottom sheet synced with [controller].
Future<void> showWordDetailSheet(
  BuildContext context, {
  required LearningController controller,
  required DictionaryEntry entry,
  VoidCallback? onViewFullDetails,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return WordDetailSheet(
            entry: entry,
            isBookmarked: controller.isBookmarked(entry.id),
            isLearned: controller.isLearned(entry.id),
            onToggleBookmark: () => controller.toggleBookmark(entry.id),
            onToggleLearned: () => controller.toggleLearned(entry.id),
            onViewFullDetails: onViewFullDetails == null
                ? null
                : () {
                    Navigator.of(sheetContext).pop();
                    onViewFullDetails();
                  },
          );
        },
      );
    },
  );
}

/// Modal detail sheet displaying a dictionary entry's English & Tamil meanings,
/// pronunciation, example sentences, bookmark, and learned actions.
class WordDetailSheet extends StatelessWidget {
  const WordDetailSheet({
    super.key,
    required this.entry,
    required this.isBookmarked,
    required this.isLearned,
    required this.onToggleBookmark,
    required this.onToggleLearned,
    this.onViewFullDetails,
  });

  final DictionaryEntry entry;
  final bool isBookmarked;
  final bool isLearned;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleLearned;
  final VoidCallback? onViewFullDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              LanguageBadge(label: entry.category),
              LanguageBadge(label: entry.partOfSpeech),
            ],
          ),
          AppSpacing.gapSm,
          Text(entry.english, style: theme.textTheme.displaySmall),
          Text(
            '${entry.tamil}  ·  ${entry.pronunciation}',
            style: AppTypography.tamil(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: colors.primary,
            ),
          ),
          AppSpacing.gapMd,
          Text(entry.meaningEn, style: theme.textTheme.bodyLarge),
          AppSpacing.gapXxs,
          Text(
            entry.meaningTa,
            style: AppTypography.tamil(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapMd,
          Container(
            width: double.infinity,
            padding: AppSpacing.compactCardPadding,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: AppSpacing.borderMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Example · எடுத்துக்காட்டு',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
                AppSpacing.gapXxs,
                Text('“${entry.exampleEn}”', style: theme.textTheme.bodyMedium),
                AppSpacing.gapXxs,
                Text(
                  '“${entry.exampleTa}”',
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
          AppSpacing.gapLg,
          Row(
            children: [
              Expanded(
                child: TransliaButton(
                  label: isLearned ? 'Learned' : 'Mark Learned',
                  icon: isLearned
                      ? Icons.check_circle_rounded
                      : Icons.school_outlined,
                  onPressed: onToggleLearned,
                ),
              ),
              AppSpacing.hGapSm,
              TransliaButton(
                label: isBookmarked ? 'Saved' : 'Save',
                icon: isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                variant: TransliaButtonVariant.outlined,
                onPressed: onToggleBookmark,
              ),
            ],
          ),
          if (onViewFullDetails != null) ...[
            AppSpacing.gapXs,
            TransliaButton(
              label: 'View Full Details',
              icon: Icons.open_in_new_rounded,
              variant: TransliaButtonVariant.ghost,
              fullWidth: true,
              onPressed: onViewFullDetails,
            ),
          ],
        ],
      ),
    );
  }
}
