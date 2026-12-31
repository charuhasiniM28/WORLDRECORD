import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Compact bilingual pill badge used for English / Tamil language tags.
class LanguageBadge extends StatelessWidget {
  const LanguageBadge({
    super.key,
    required this.label,
    this.isTamil = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final bool isTamil;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = backgroundColor ??
        (isTamil ? colors.secondaryContainer : colors.primaryContainer);
    final fg = foregroundColor ??
        (isTamil ? colors.onSecondaryContainer : colors.onPrimaryContainer);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderPill,
      ),
      child: Text(
        label,
        style: isTamil
            ? AppTypography.tamil(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: fg,
              )
            : AppTypography.english(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.2,
                letterSpacing: 0.3,
                color: fg,
              ),
      ),
    );
  }
}
