import 'package:material_ui/material_ui.dart';

import '../models/onboarding_item.dart';
import '../theme/theme.dart';
import 'language_badge.dart';

/// Crisp vector-style illustrations tailored to Translia's Tamil–English
/// dictionary features. Adapts cleanly to both light and dark themes.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
    this.height = 240,
  });

  final OnboardingIllustrationType type;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: switch (type) {
        OnboardingIllustrationType.lookup => const _LookupIllustration(),
        OnboardingIllustrationType.pronunciation =>
          const _PronunciationIllustration(),
        OnboardingIllustrationType.bookmarks => const _BookmarksIllustration(),
      },
    );
  }
}

class _IllustrationBackdrop extends StatelessWidget {
  const _IllustrationBackdrop({required this.accent, required this.child});

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 224,
          height: 224,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: isDark ? 0.24 : 0.16),
                accent.withValues(alpha: isDark ? 0.05 : 0.02),
              ],
            ),
          ),
        ),
        Positioned(
          top: 22,
          right: 42,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.amberLight.withValues(alpha: isDark ? 0.38 : 0.65),
            ),
          ),
        ),
        Positioned(
          bottom: 26,
          left: 38,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.4),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LookupIllustration extends StatelessWidget {
  const _LookupIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return _IllustrationBackdrop(
      accent: colors.primary,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Search bar mockup
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppSpacing.borderPill,
                border: Border.all(color: colors.primary.withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: colors.primary, size: 20),
                  AppSpacing.hGapXs,
                  Expanded(
                    child: Text('Light', style: theme.textTheme.titleSmall),
                  ),
                  const LanguageBadge(label: 'EN ↔ TA'),
                ],
              ),
            ),
            AppSpacing.gapSm,
            // Result card mockup
            Container(
              width: double.infinity,
              padding: AppSpacing.compactCardPadding,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppSpacing.borderLg,
                border: Border.all(color: custom.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ஒளி',
                        style: AppTypography.tamil(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: colors.primary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: AppSpacing.borderXs,
                        ),
                        child: Text(
                          'noun',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapXxs,
                  Text(
                    'Oḷi · Brightness, radiance, glow',
                    style: theme.textTheme.bodySmall,
                  ),
                  AppSpacing.gapXs,
                  _SkeletonLine(
                    widthFactor: 0.9,
                    color: colors.surfaceContainerHighest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PronunciationIllustration extends StatelessWidget {
  const _PronunciationIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return _IllustrationBackdrop(
      accent: colors.secondary,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: Container(
          padding: AppSpacing.compactCardPadding,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppSpacing.borderLg,
            border: Border.all(color: custom.cardBorder),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: AppSpacing.borderMd,
                    ),
                    child: Icon(
                      Icons.volume_up_rounded,
                      color: colors.secondary,
                      size: 24,
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'வணக்கம்',
                          style: AppTypography.tamil(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          '/va-ṇak-kam/ · Hello',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.gapSm,
              SizedBox(
                height: 28,
                width: double.infinity,
                child: CustomPaint(
                  painter: _WaveformPainter(color: colors.secondary),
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
                      '“Vanakkam, how are you?”',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '“வணக்கம், நலமா?”',
                      style: AppTypography.tamil(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const heights = <double>[
      0.28, 0.55, 0.4, 0.85, 0.62, 0.95, 0.48, 0.78,
      0.9, 0.52, 0.72, 0.42, 0.65, 0.35, 0.5, 0.25,
    ];
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;

    final step = size.width / (heights.length - 1);
    final midY = size.height / 2;

    for (var i = 0; i < heights.length; i++) {
      final half = (size.height * heights[i]) / 2;
      paint.color = color.withValues(alpha: i < 10 ? 0.9 : 0.3);
      final x = i * step;
      canvas.drawLine(Offset(x, midY - half), Offset(x, midY + half), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BookmarksIllustration extends StatelessWidget {
  const _BookmarksIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return _IllustrationBackdrop(
      accent: colors.tertiary,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SavedWordTile(
              wordEn: 'Bridge',
              wordTa: 'பாலம்',
              accent: colors.primary,
            ),
            AppSpacing.gapXs,
            _SavedWordTile(
              wordEn: 'Serenity',
              wordTa: 'அமைதி',
              accent: colors.secondary,
            ),
            AppSpacing.gapSm,
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: custom.successContainer,
                borderRadius: AppSpacing.borderPill,
                border: Border.all(
                  color: custom.success.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.offline_pin_rounded,
                    size: 18,
                    color: custom.success,
                  ),
                  AppSpacing.hGapXs,
                  Flexible(
                    child: Text(
                      'Offline ready · ஆஃப்லைன்',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tamil(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: theme.brightness == Brightness.dark
                            ? custom.success
                            : AppColors.successLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedWordTile extends StatelessWidget {
  const _SavedWordTile({
    required this.wordEn,
    required this.wordTa,
    required this.accent,
  });

  final String wordEn;
  final String wordTa;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppSpacing.borderMd,
        border: Border.all(color: custom.cardBorder),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(Icons.menu_book_rounded, color: accent, size: 18),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(wordEn, style: theme.textTheme.titleSmall),
                Text(
                  wordTa,
                  style: AppTypography.tamil(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.bookmark_rounded, color: colors.tertiary, size: 22),
        ],
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppSpacing.borderPill,
        ),
      ),
    );
  }
}
