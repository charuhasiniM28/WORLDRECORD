import 'package:material_ui/material_ui.dart';

import '../services/pronunciation_service.dart';
import '../theme/theme.dart';
import 'language_badge.dart';
import 'translia_card.dart';

/// Compact icon control for playing and pausing English or Tamil pronunciation.
class PronunciationIconButton extends StatelessWidget {
  const PronunciationIconButton({
    super.key,
    required this.controller,
    required this.audioKey,
    required this.text,
    required this.language,
    this.foregroundColor,
    this.backgroundColor,
    this.size = 40,
  });

  final PronunciationController controller;
  final String audioKey;
  final String text;
  final PronunciationLanguage language;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isTamil = language == PronunciationLanguage.tamil;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final playing = controller.isPlaying(audioKey);
        final paused = controller.isPaused(audioKey);
        final defaultFg = isTamil ? colors.secondary : colors.primary;
        final fg = foregroundColor ?? defaultFg;
        final bg = backgroundColor ??
            (playing
                ? fg.withValues(alpha: 0.16)
                : fg.withValues(alpha: 0.1));
        final tooltip = playing
            ? 'Pause ${language.label} pronunciation'
            : paused
                ? 'Resume ${language.label} pronunciation'
                : 'Play ${language.label} pronunciation';

        return SizedBox(
          width: size,
          height: size,
          child: IconButton(
            tooltip: tooltip,
            onPressed: () => controller.togglePlayPause(
              key: audioKey,
              text: text,
              language: language,
            ),
            style: IconButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              padding: EdgeInsets.zero,
            ),
            icon: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: size * 0.56,
            ),
          ),
        );
      },
    );
  }
}

/// Card control displaying a word's phonetic guide alongside Play/Pause and
/// Stop audio controls for English or Tamil pronunciation.
class PronunciationCard extends StatelessWidget {
  const PronunciationCard({
    super.key,
    required this.controller,
    required this.audioKey,
    required this.text,
    required this.phonetic,
    required this.language,
    required this.caption,
  });

  final PronunciationController controller;
  final String audioKey;
  final String text;
  final String phonetic;
  final PronunciationLanguage language;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isTamil = language == PronunciationLanguage.tamil;
    final accent = isTamil ? colors.secondary : colors.primary;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final playing = controller.isPlaying(audioKey);
        final paused = controller.isPaused(audioKey);
        final active = playing || paused;

        final statusLabel = playing
            ? 'Playing...'
            : paused
                ? 'Paused'
                : caption;

        return TransliaCard(
          padding: AppSpacing.compactCardPadding,
          variant:
              active ? TransliaCardVariant.filled : TransliaCardVariant.outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  LanguageBadge(
                    label: isTamil ? 'தமிழ்' : 'EN',
                    isTamil: isTamil,
                  ),
                  const Spacer(),
                  Icon(
                    playing
                        ? Icons.volume_up_rounded
                        : isTamil
                            ? Icons.graphic_eq_rounded
                            : Icons.record_voice_over_rounded,
                    size: AppSpacing.iconSm,
                    color: accent,
                  ),
                ],
              ),
              AppSpacing.gapSm,
              Text(
                phonetic.isNotEmpty ? phonetic : '—',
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
                statusLabel,
                style: isTamil && !active
                    ? AppTypography.tamil(
                        fontSize: 11.5,
                        height: 1.35,
                        color: colors.onSurfaceVariant,
                      )
                    : theme.textTheme.bodySmall?.copyWith(
                        color: playing ? accent : colors.onSurfaceVariant,
                        fontWeight: playing ? FontWeight.w600 : FontWeight.w400,
                      ),
              ),
              AppSpacing.gapSm,
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => controller.togglePlayPause(
                      key: audioKey,
                      text: text,
                      language: language,
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      minimumSize: const Size(0, 36),
                      backgroundColor: playing
                          ? accent
                          : accent.withValues(alpha: 0.14),
                      foregroundColor: playing ? colors.surface : accent,
                    ),
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 18,
                    ),
                    label: Text(
                      playing
                          ? 'Pause'
                          : paused
                              ? 'Resume'
                              : 'Play',
                    ),
                  ),
                  if (active)
                    IconButton(
                      tooltip: 'Stop ${language.label} pronunciation',
                      onPressed: controller.stop,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        Icons.stop_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
