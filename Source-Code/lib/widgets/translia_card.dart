import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

enum TransliaCardVariant { outlined, filled, elevated, gradient }

/// Reusable card container following Translia surface, border, and spacing tokens.
class TransliaCard extends StatelessWidget {
  const TransliaCard({
    super.key,
    required this.child,
    this.variant = TransliaCardVariant.outlined,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.borderRadius = AppSpacing.borderLg,
    this.gradient,
  });

  final Widget child;
  final TransliaCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;

    final decoration = switch (variant) {
      TransliaCardVariant.outlined => BoxDecoration(
          color: colors.surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: custom.cardBorder,
            width: AppSpacing.borderThin,
          ),
        ),
      TransliaCardVariant.filled => BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: borderRadius,
        ),
      TransliaCardVariant.elevated => BoxDecoration(
          color: colors.surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: custom.cardBorder.withValues(alpha: 0.6),
            width: AppSpacing.borderThin,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      TransliaCardVariant.gradient => BoxDecoration(
          gradient: gradient ?? custom.heroGradient,
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
    };

    final content = Padding(padding: padding, child: child);

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(onTap: onTap, borderRadius: borderRadius, child: content)
            : content,
      ),
    );
  }
}
