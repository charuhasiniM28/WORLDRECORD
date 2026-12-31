import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Branded Translia splash screen with vector logo emblem, choreographed
/// entrance animation, gentle ambient halo, and smooth loading bar before
/// fading into [nextScreenBuilder].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.nextScreenBuilder,
    this.duration = const Duration(milliseconds: 2400),
    this.transitionDuration = const Duration(milliseconds: 450),
  });

  final WidgetBuilder nextScreenBuilder;
  final Duration duration;
  final Duration transitionDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _loopController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textOpacity;
  late final Animation<double> _footerOpacity;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.28, 0.82, curve: Curves.easeOutCubic),
      ),
    );
    _textOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.78, curve: Curves.easeOut),
    );
    _footerOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
    _navigationTimer = Timer(widget.duration, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: widget.transitionDuration,
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreenBuilder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final custom = context.transliaColors;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: custom.heroGradient),
        child: Stack(
          children: [
            // Soft decorative ambient orbs
            Positioned(
              top: -90,
              right: -70,
              child: _AmbientOrb(
                size: 260,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _AmbientOrb(
                size: 290,
                color: AppColors.tealLight.withValues(alpha: 0.14),
              ),
            ),
            // Centered branding + bottom loader
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xxl,
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _logoOpacity,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: _PulsingLogoHalo(
                          animation: _loopController,
                          child: const TransliaLogo(size: 112),
                        ),
                      ),
                    ),
                    AppSpacing.gapXl,
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Column(
                          children: [
                            Text(
                              'Translia',
                              style: theme.textTheme.displayLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                              ),
                            ),
                            AppSpacing.gapXs,
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                LanguageBadge(
                                  label: 'English',
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  foregroundColor: Colors.white,
                                ),
                                Icon(
                                  Icons.swap_horiz_rounded,
                                  color: Colors.white.withValues(alpha: 0.85),
                                  size: AppSpacing.iconMd,
                                ),
                                LanguageBadge(
                                  label: 'தமிழ்',
                                  isTamil: true,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  foregroundColor: Colors.white,
                                ),
                              ],
                            ),
                            AppSpacing.gapSm,
                            Text(
                              'Bridge words seamlessly across languages',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.86),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            AppSpacing.gapXxs,
                            Text(
                              'மொழிகளுக்கு இடையே எளிதான இணைப்பு',
                              style: AppTypography.tamil(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _footerOpacity,
                      child: Column(
                        children: [
                          _SmoothLoadingBar(animation: _loopController),
                          AppSpacing.gapSm,
                          Text(
                            'Loading Translia · தயாராகிறது...',
                            style: AppTypography.tamil(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class _PulsingLogoHalo extends StatelessWidget {
  const _PulsingLogoHalo({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, logo) {
        final wave = Curves.easeInOut.transform(
          animation.value <= 0.5
              ? animation.value * 2
              : (1.0 - animation.value) * 2,
        );
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 112 + (wave * 34),
              height: 112 + (wave * 34),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36 + (wave * 8)),
                color: Colors.white.withValues(alpha: 0.14 * (1 - wave * 0.55)),
              ),
            ),
            logo!,
          ],
        );
      },
      child: child,
    );
  }
}

class _SmoothLoadingBar extends StatelessWidget {
  const _SmoothLoadingBar({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 6,
      child: ClipRRect(
        borderRadius: AppSpacing.borderPill,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: Colors.white.withValues(alpha: 0.22)),
            ),
            AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final t = Curves.easeInOutCubic.transform(animation.value);
                final alignmentX = -1.6 + (t * 3.2);
                return Align(
                  alignment: Alignment(alignmentX, 0),
                  child: Container(
                    width: 68,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: AppSpacing.borderPill,
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.white,
                          AppColors.amberLight,
                          Colors.white.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
