import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Vector-drawn Translia brand emblem combining English ("A") and Tamil ("அ")
/// inside overlapping rounded speech tiles linked by a subtle bridge arc.
class TransliaLogo extends StatelessWidget {
  const TransliaLogo({
    super.key,
    this.size = 96,
    this.onGradient = true,
  });

  final double size;

  /// When `true`, renders crisp white/glass surfaces suited for dark or
  /// gradient backgrounds (like the splash screen). When `false`, uses the
  /// brand indigo/teal gradient for light surfaces.
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(size * 0.28);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: onGradient
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.24),
                  Colors.white.withValues(alpha: 0.08),
                ],
              )
            : context.transliaColors.heroGradient,
        border: Border.all(
          color: onGradient
              ? Colors.white.withValues(alpha: 0.36)
              : Colors.transparent,
          width: size * 0.02,
        ),
        boxShadow: [
          BoxShadow(
            color: onGradient
                ? Colors.black.withValues(alpha: 0.18)
                : AppColors.indigo.withValues(alpha: 0.25),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _TransliaGlyphPainter(size: size),
        child: Stack(
          children: [
            // Top-left English "A" badge
            Positioned(
              left: size * 0.16,
              top: size * 0.16,
              child: Container(
                width: size * 0.42,
                height: size * 0.42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size * 0.14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: size * 0.08,
                      offset: Offset(0, size * 0.03),
                    ),
                  ],
                ),
                child: Text(
                  'A',
                  style: AppTypography.english(
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: AppColors.indigo,
                  ),
                ),
              ),
            ),
            // Bottom-right Tamil "அ" badge
            Positioned(
              right: size * 0.16,
              bottom: size * 0.16,
              child: Container(
                width: size * 0.44,
                height: size * 0.44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(size * 0.14),
                  border: Border.all(
                    color: Colors.white,
                    width: size * 0.025,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: size * 0.08,
                      offset: Offset(0, size * 0.03),
                    ),
                  ],
                ),
                child: Text(
                  'அ',
                  style: AppTypography.tamil(
                    fontSize: size * 0.22,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: AppColors.tealDeep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransliaGlyphPainter extends CustomPainter {
  const _TransliaGlyphPainter({required this.size});

  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.028
      ..strokeCap = StrokeCap.round;

    // Subtle bridge arc connecting top-right of "A" tile to "அ" tile
    final upperArc = Path()
      ..moveTo(canvasSize.width * 0.60, canvasSize.height * 0.25)
      ..quadraticBezierTo(
        canvasSize.width * 0.78,
        canvasSize.height * 0.26,
        canvasSize.width * 0.76,
        canvasSize.height * 0.42,
      );
    canvas.drawPath(upperArc, arcPaint);

    // Subtle complementary lower arc
    final lowerArc = Path()
      ..moveTo(canvasSize.width * 0.40, canvasSize.height * 0.75)
      ..quadraticBezierTo(
        canvasSize.width * 0.22,
        canvasSize.height * 0.74,
        canvasSize.width * 0.24,
        canvasSize.height * 0.58,
      );
    canvas.drawPath(lowerArc, arcPaint);

    // Small glowing accent dot symbolizing instant language flow
    final dotPaint = Paint()
      ..color = AppColors.amberLight.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(canvasSize.width * 0.74, canvasSize.height * 0.26),
      size * 0.032,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TransliaGlyphPainter oldDelegate) =>
      oldDelegate.size != size;
}
