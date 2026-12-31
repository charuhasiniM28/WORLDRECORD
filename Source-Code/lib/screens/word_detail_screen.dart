import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../providers/learning_controller.dart';
import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Full detailed word screen displaying translations, meanings, pronunciation
/// with Play/Pause audio controls, synonyms, parts of speech, and examples in
/// both English and Tamil.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.controller,
    required this.entry,
    this.pronunciationController,
  });

  final LearningController controller;
  final DictionaryEntry entry;
  final PronunciationController? pronunciationController;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late final PronunciationController _pronunciation;
  late final bool _ownsPronunciation;

  @override
  void initState() {
    super.initState();
    _ownsPronunciation = widget.pronunciationController == null;
    _pronunciation =
        widget.pronunciationController ?? PronunciationController();
  }

  @override
  void dispose() {
    if (_ownsPronunciation) {
      _pronunciation.dispose();
    }
    super.dispose();
  }

  Future<void> _copyWord(BuildContext context) async {
    final entry = widget.entry;
    final text = '${entry.english} — ${entry.tamil}\n'
        'EN: ${entry.meaningEn}\n'
        'TA: ${entry.meaningTa}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied “${entry.english} · ${entry.tamil}”'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final entry = widget.entry;
    final enAudioKey = 'detail_en_${entry.id}';
    final taAudioKey = 'detail_ta_${entry.id}';

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isBookmarked = widget.controller.isBookmarked(entry.id);
        final isLearned = widget.controller.isLearned(entry.id);
        final posLabelEn = entry.partOfSpeech.isEmpty
            ? '—'
            : '${entry.partOfSpeech[0].toUpperCase()}${entry.partOfSpeech.substring(1)}';
        final posLabelTa =
            entry.partOfSpeechTa.isEmpty ? '—' : entry.partOfSpeechTa;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Word Details · சொல் விவரம்',
              style: AppTypography.tamil(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: colors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'Copy word',
                onPressed: () => _copyWord(context),
                icon: const Icon(Icons.copy_rounded),
              ),
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
                onPressed: () => widget.controller.toggleBookmark(entry.id),
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color:
                      isBookmarked ? colors.tertiary : colors.onSurfaceVariant,
                ),
              ),
              AppSpacing.hGapXs,
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    // Hero Translations Card
                    TransliaCard(
                      variant: TransliaCardVariant.gradient,
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              LanguageBadge(
                                label: entry.category,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                              ),
                              LanguageBadge(
                                label: entry.level.label,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                              ),
                              LanguageBadge(
                                label: posLabelEn,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                              ),
                              if (entry.partOfSpeechTa.isNotEmpty)
                                LanguageBadge(
                                  label: entry.partOfSpeechTa,
                                  isTamil: true,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.2),
                                  foregroundColor: Colors.white,
                                ),
                              if (isLearned)
                                LanguageBadge(
                                  label: 'Learned',
                                  backgroundColor: AppColors.successSoftLight,
                                  foregroundColor: AppColors.successLight,
                                ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          Text(
                            'Translations · மொழிபெயர்ப்புகள்',
                            style: AppTypography.tamil(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          AppSpacing.gapXxs,
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.english,
                                  style: theme.textTheme.displayMedium
                                      ?.copyWith(color: Colors.white),
                                ),
                              ),
                              PronunciationIconButton(
                                controller: _pronunciation,
                                audioKey: enAudioKey,
                                text: entry.english,
                                language: PronunciationLanguage.english,
                                foregroundColor: Colors.white,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.tamil,
                                  style: AppTypography.tamil(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                    color: Colors.white.withValues(alpha: 0.96),
                                  ),
                                ),
                              ),
                              PronunciationIconButton(
                                controller: _pronunciation,
                                audioKey: taAudioKey,
                                text: entry.tamil,
                                language: PronunciationLanguage.tamil,
                                foregroundColor: Colors.white,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Inline audio error banner if TTS reports an issue
                    ListenableBuilder(
                      listenable: _pronunciation,
                      builder: (context, _) {
                        final error = _pronunciation.errorMessage;
                        if (error == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: TransliaCard(
                            variant: TransliaCardVariant.filled,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.volume_off_rounded,
                                  size: 20,
                                  color: custom.warning,
                                ),
                                AppSpacing.hGapXs,
                                Expanded(
                                  child: Text(
                                    error,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Dismiss audio notice',
                                  onPressed: _pronunciation.clearError,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapLg,
                    // Meanings in both languages
                    const SectionHeader(
                      title: 'Meanings · பொருள்கள்',
                      subtitle: 'Definitions in English and Tamil',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LanguageBadge(label: 'EN Meaning'),
                          AppSpacing.gapXs,
                          Text(
                            entry.meaningEn,
                            style: theme.textTheme.bodyLarge,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Divider(
                              height: 1,
                              color: custom.cardBorder,
                            ),
                          ),
                          const LanguageBadge(
                            label: 'தமிழ் பொருள்',
                            isTamil: true,
                          ),
                          AppSpacing.gapXs,
                          Text(
                            entry.meaningTa,
                            style: AppTypography.tamil(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1.55,
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,
                    // Pronunciation in both languages with Play/Pause controls
                    const SectionHeader(
                      title: 'Pronunciation · உச்சரிப்பு',
                      subtitle:
                          'Play, pause, or stop English and Tamil audio',
                    ),
                    AppSpacing.gapSm,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: PronunciationCard(
                            controller: _pronunciation,
                            audioKey: enAudioKey,
                            text: entry.english,
                            phonetic: entry.pronunciationEn,
                            language: PronunciationLanguage.english,
                            caption: 'English phonetic',
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: PronunciationCard(
                            controller: _pronunciation,
                            audioKey: taAudioKey,
                            text: entry.tamil,
                            phonetic: entry.pronunciation,
                            language: PronunciationLanguage.tamil,
                            caption: 'Tamil transliteration',
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapLg,
                    // Part of speech in both languages
                    const SectionHeader(
                      title: 'Part of Speech · சொல் வகை',
                      subtitle: 'Grammatical category in both languages',
                    ),
                    AppSpacing.gapSm,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _BilingualInfoTile(
                            badgeLabel: 'EN',
                            isTamil: false,
                            icon: Icons.label_outline_rounded,
                            value: posLabelEn,
                            caption: 'English grammar',
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Expanded(
                          child: _BilingualInfoTile(
                            badgeLabel: 'தமிழ்',
                            isTamil: true,
                            icon: Icons.category_outlined,
                            value: posLabelTa,
                            caption: 'இலக்கண வகை',
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapLg,
                    // Synonyms in both languages
                    const SectionHeader(
                      title: 'Synonyms · இணைச்சொற்கள்',
                      subtitle: 'Related words in English and Tamil',
                    ),
                    AppSpacing.gapSm,
                    TransliaCard(
                      padding: AppSpacing.compactCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LanguageBadge(label: 'English Synonyms'),
                          AppSpacing.gapXs,
                          if (entry.synonymsEn.isEmpty)
                            Text(
                              'No English synonyms added yet.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: entry.synonymsEn
                                  .map(
                                    (word) => Chip(
                                      label: Text(
                                        word,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(color: colors.primary),
                                      ),
                                      backgroundColor: colors.primaryContainer
                                          .withValues(alpha: 0.55),
                                      side: BorderSide.none,
                                    ),
                                  )
                                  .toList(),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Divider(
                              height: 1,
                              color: custom.cardBorder,
                            ),
                          ),
                          const LanguageBadge(
                            label: 'தமிழ் இணைச்சொற்கள்',
                            isTamil: true,
                          ),
                          AppSpacing.gapXs,
                          if (entry.synonymsTa.isEmpty)
                            Text(
                              'No Tamil synonyms added yet.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: entry.synonymsTa
                                  .map(
                                    (word) => Chip(
                                      label: Text(
                                        word,
                                        style: AppTypography.tamil(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.35,
                                          color: colors.secondary,
                                        ),
                                      ),
                                      backgroundColor: colors.secondaryContainer
                                          .withValues(alpha: 0.65),
                                      side: BorderSide.none,
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,
                    // Examples in both languages
                    const SectionHeader(
                      title: 'Examples · எடுத்துக்காட்டுகள்',
                      subtitle:
                          'Clear English & Tamil sentences with translations',
                    ),
                    AppSpacing.gapSm,
                    ...entry.allExamples.asMap().entries.map((item) {
                      final index = item.key;
                      final example = item.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Container(
                          width: double.infinity,
                          padding: AppSpacing.compactCardPadding,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHigh,
                            borderRadius: AppSpacing.borderMd,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  LanguageBadge(
                                    label: 'Example ${index + 1}',
                                  ),
                                  LanguageBadge(
                                    label: example.context,
                                    backgroundColor: colors.surface,
                                    foregroundColor: colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                              AppSpacing.gapSm,
                              Text(
                                'EN',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '“${example.english}”',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              AppSpacing.gapXs,
                              Text(
                                'தமிழ்',
                                style: AppTypography.tamil(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                  color: colors.secondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '“${example.tamil}”',
                                style: AppTypography.tamil(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                  color: colors.onSurface,
                                ),
                              ),
                              if (example.note.isNotEmpty) ...[
                                AppSpacing.gapXs,
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.lightbulb_outline_rounded,
                                      size: 16,
                                      color: custom.info,
                                    ),
                                    AppSpacing.hGapXxs,
                                    Expanded(
                                      child: Text(
                                        example.note,
                                        style: AppTypography.tamil(
                                          fontSize: 12,
                                          height: 1.45,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                    AppSpacing.gapMd,
                    // Primary actions
                    Row(
                      children: [
                        Expanded(
                          child: TransliaButton(
                            label: isLearned ? 'Learned' : 'Mark Learned',
                            icon: isLearned
                                ? Icons.check_circle_rounded
                                : Icons.school_outlined,
                            onPressed: () =>
                                widget.controller.toggleLearned(entry.id),
                          ),
                        ),
                        AppSpacing.hGapSm,
                        TransliaButton(
                          label: isBookmarked ? 'Saved' : 'Save',
                          icon: isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          variant: TransliaButtonVariant.outlined,
                          onPressed: () =>
                              widget.controller.toggleBookmark(entry.id),
                        ),
                      ],
                    ),
                    AppSpacing.gapMd,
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

class _BilingualInfoTile extends StatelessWidget {
  const _BilingualInfoTile({
    required this.badgeLabel,
    required this.isTamil,
    required this.icon,
    required this.value,
    required this.caption,
  });

  final String badgeLabel;
  final bool isTamil;
  final IconData icon;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TransliaCard(
      padding: AppSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LanguageBadge(label: badgeLabel, isTamil: isTamil),
              const Spacer(),
              Icon(
                icon,
                size: AppSpacing.iconSm,
                color: isTamil ? colors.secondary : colors.primary,
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            value,
            style: isTamil
                ? AppTypography.tamil(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: colors.onSurface,
                  )
                : theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: isTamil
                ? AppTypography.tamil(
                    fontSize: 11.5,
                    height: 1.35,
                    color: colors.onSurfaceVariant,
                  )
                : theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
