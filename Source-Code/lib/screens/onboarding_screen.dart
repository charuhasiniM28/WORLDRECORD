import 'package:material_ui/material_ui.dart';

import '../models/onboarding_item.dart';
import '../services/preferences_service.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Multi-step onboarding flow introducing Translia's Tamil–English dictionary
/// features with vector illustrations, progress dots, and navigation controls.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
    this.items = OnboardingItem.pages,
    this.preferencesService = const PreferencesService(),
  });

  final VoidCallback onFinished;
  final List<OnboardingItem> items;
  final PreferencesService preferencesService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;

  bool get _isFirstPage => _currentIndex == 0;
  bool get _isLastPage => _currentIndex == widget.items.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await widget.preferencesService.setOnboardingCompleted(true);
    if (!mounted) return;
    widget.onFinished();
  }

  void _goNext() {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    if (_isFirstPage) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                // Top bar: brand mark + Skip action
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.translate_rounded,
                        color: colors.primary,
                        size: AppSpacing.iconMd,
                      ),
                      AppSpacing.hGapXs,
                      Text(
                        'Translia',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (!_isLastPage)
                        TextButton(
                          onPressed: _completeOnboarding,
                          child: const Text('Skip · தவிர்'),
                        )
                      else
                        const SizedBox(height: AppSpacing.buttonHeightSm),
                    ],
                  ),
                ),
                // Swipeable slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.items.length,
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return _OnboardingSlide(item: widget.items[index]);
                    },
                  ),
                ),
                // Dots + Navigation buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    children: [
                      _PageDots(
                        count: widget.items.length,
                        currentIndex: _currentIndex,
                      ),
                      AppSpacing.gapLg,
                      Row(
                        children: [
                          if (!_isFirstPage) ...[
                            TransliaButton(
                              label: 'Back',
                              icon: Icons.arrow_back_rounded,
                              variant: TransliaButtonVariant.outlined,
                              onPressed: _goBack,
                            ),
                            AppSpacing.hGapSm,
                          ],
                          Expanded(
                            child: TransliaButton(
                              label: _isLastPage
                                  ? 'Get Started · தொடங்கு'
                                  : 'Next · அடுத்து',
                              icon: _isLastPage
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: TransliaButtonSize.large,
                              fullWidth: true,
                              onPressed: _goNext,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.item});

  final OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          AppSpacing.gapSm,
          OnboardingIllustration(type: item.illustration),
          AppSpacing.gapXl,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              LanguageBadge(label: item.badgeEn),
              LanguageBadge(label: item.badgeTa, isTamil: true),
            ],
          ),
          AppSpacing.gapMd,
          Text(
            item.titleEn,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapXxs,
          Text(
            item.titleTa,
            style: AppTypography.tamil(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: colors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapSm,
          Text(
            item.descriptionEn,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapXs,
          Text(
            item.descriptionTa,
            style: AppTypography.tamil(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              height: 1.55,
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.currentIndex});

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final active = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          height: 8,
          width: active ? 28 : 8,
          decoration: BoxDecoration(
            color: active
                ? colors.primary
                : colors.outlineVariant,
            borderRadius: AppSpacing.borderPill,
          ),
        );
      }),
    );
  }
}
