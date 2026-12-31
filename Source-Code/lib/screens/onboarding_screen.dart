import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../widgets/orniva_logo.dart';
import '../widgets/orniva_page_container.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.explore_outlined,
      eyebrow: 'LEARN HERITAGE',
      title: 'Discover Timeless Crafts',
      description:
          'Explore the history, techniques, and signature pieces behind Kundan, Temple, Meenakari, and Tarakasi traditions.',
    ),
    _OnboardingSlide(
      icon: Icons.auto_awesome_outlined,
      eyebrow: 'DESIGN STUDIO',
      title: 'Craft Your Own Concepts',
      description:
          'Combine traditional metals, gemstones, craft styles, and motifs to compose original heritage jewellery ideas.',
    ),
    _OnboardingSlide(
      icon: Icons.offline_pin_outlined,
      eyebrow: 'SAVED OFFLINE',
      title: 'Keep Your Collection Private',
      description:
          'Bookmark crafts, track learning progress, and save every custom design securely on your device without a server.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: OrnivaPageContainer(
          maxWidth: 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: Row(
                  children: [
                    OrnivaLogo(size: 38, onDark: isDark),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppConstants.appName,
                      style: textTheme.titleLarge?.copyWith(letterSpacing: 2.2),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onFinished,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 148,
                              height: 148,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? const [
                                          AppColors.maroonDarkContainer,
                                          AppColors.goldDarkContainer,
                                        ]
                                      : const [
                                          AppColors.maroonSoft,
                                          AppColors.goldSoft,
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                  color: colors.secondary.withValues(alpha: 0.55),
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                slide.icon,
                                size: 62,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxxl),
                            Text(
                              slide.eyebrow,
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.secondary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (index) {
                          final active = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? colors.primary
                                  : colors.outline,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _nextPage,
                        icon: Icon(
                          isLastPage
                              ? Icons.diamond_outlined
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                        label: Text(isLastPage ? 'Get Started' : 'Continue'),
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
