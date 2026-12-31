import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

enum TransliaButtonVariant { primary, secondary, outlined, ghost, destructive }

enum TransliaButtonSize { small, medium, large }

/// Reusable button component following Translia spacing, radii, and colors.
class TransliaButton extends StatelessWidget {
  const TransliaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TransliaButtonVariant.primary,
    this.size = TransliaButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final TransliaButtonVariant variant;
  final TransliaButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  double get _height => switch (size) {
        TransliaButtonSize.small => AppSpacing.buttonHeightSm,
        TransliaButtonSize.medium => AppSpacing.buttonHeightMd,
        TransliaButtonSize.large => AppSpacing.buttonHeightLg,
      };

  double get _iconSize => switch (size) {
        TransliaButtonSize.small => AppSpacing.iconSm,
        TransliaButtonSize.medium => AppSpacing.iconMd,
        TransliaButtonSize.large => AppSpacing.iconMd,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final foregroundColor = switch (variant) {
      TransliaButtonVariant.primary => colors.onPrimary,
      TransliaButtonVariant.secondary => colors.onSecondaryContainer,
      TransliaButtonVariant.outlined => colors.primary,
      TransliaButtonVariant.ghost => colors.primary,
      TransliaButtonVariant.destructive => colors.onError,
    };

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          AppSpacing.hGapXs,
        ] else if (icon != null) ...[
          Icon(icon, size: _iconSize),
          AppSpacing.hGapXs,
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    final padding = switch (size) {
      TransliaButtonSize.small => const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
      TransliaButtonSize.medium => AppSpacing.buttonPadding,
      TransliaButtonSize.large => const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
    };

    final minSize = Size(fullWidth ? double.infinity : 0, _height);

    final button = switch (variant) {
      TransliaButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
          ),
          child: child,
        ),
      TransliaButtonVariant.secondary => ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
          ),
          child: child,
        ),
      TransliaButtonVariant.outlined => OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
          ),
          child: child,
        ),
      TransliaButtonVariant.ghost => TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
          ),
          child: child,
        ),
      TransliaButtonVariant.destructive => FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          child: child,
        ),
    };

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
