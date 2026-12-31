import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../widgets/onboarding_artwork.dart';
import '../widgets/orniva_logo.dart';
import '../widgets/orniva_page_container.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.artwork,
    required this.stepLabel,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final OnboardingArtworkType artwork;
  final String stepLabel;
  final String eyebrow;
  final String title;
  final String description;
  final List<String> highlights;
}

/// Three-screen onboarding flow explaining exploration, learning, and design.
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
      artwork: OnboardingArtworkType.explore,
      stepLabel: '1 of 3',
      eyebrow: 'EXPLORE HERITAGE',
      title: 'Traditional Jewellery Exploration',
      description:
          'Browse regional Indian jewellery traditions — from Jaipur Kundan and Meenakari to South Indian Temple jewellery and Odisha Tarakasi filigree.',
      highlights: ['Regional Origins', 'Signature Pieces', 'Historic Eras'],
    ),
    _OnboardingSlide(
      artwork: OnboardingArtworkType.learn,
      stepLabel: '2 of 3',
      eyebrow: 'GUIDED LEARNING',
      title: 'Jewellery Learning Modules',
      description:
          'Study authentic materials, artisan techniques, and setting steps through structured guides, bookmarks, and quick offline knowledge quizzes.',
      highlights: ['Craft Techniques', 'Material Guides', 'Progress Quizzes'],
    ),
    _OnboardingSlide(
      artwork: OnboardingArtworkType.design,
      stepLabel: '3 of 3',
      eyebrow: 'DESIGN STUDIO',
      title: 'Personal Jewellery Designing',
      description:
          'Compose your own traditional jewellery concepts by combining metals, gemstones, craft styles, and motifs — saved privately on your device.',
      highlights: ['Custom Combinations', 'Motif Selection', 'Offline Collection'],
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

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFirstPage = _currentPage == 0;
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: OrnivaPageContainer(
          maxWidth: 580,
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
                    if (!isLastPage)
                      TextButton(
                        onPressed: widget.onFinished,
                        child: const Text('Skip'),
                      )
                    else
                      Text(
                        _slides[_currentPage].stepLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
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
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OnboardingArtwork(type: slide.artwork),
                            const SizedBox(height: AppSpacing.xxl),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: colors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${slide.eyebrow}  •  ${slide.stepLabel}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              alignment: WrapAlignment.center,
                              children: slide.highlights
                                  .map(
                                    (label) => Chip(
                                      avatar: Icon(
                                        Icons.diamond_outlined,
                                        size: 14,
                                        color: colors.secondary,
                                      ),
                                      label: Text(label),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xxl,
                ),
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
                            width: active ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active ? colors.primary : colors.outline,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        if (!isFirstPage) ...[
                          OutlinedButton.icon(
                            onPressed: _previousPage,
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Back'),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _nextPage,
                            icon: Icon(
                              isLastPage
                                  ? Icons.diamond_outlined
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: Text(isLastPage ? 'Get started' : 'Next'),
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
    );
  }
}
