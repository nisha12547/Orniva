import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'providers/orniva_provider.dart';
import 'routes/app_routes.dart';
import 'screens/dashboard_screen.dart';
import 'screens/design_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/orniva_bottom_nav.dart';

enum _LaunchStage { splash, onboarding, main }

class OrnivaApp extends StatefulWidget {
  const OrnivaApp({
    super.key,
    this.provider,
    this.showSplash = true,
  });

  final OrnivaProvider? provider;
  final bool showSplash;

  @override
  State<OrnivaApp> createState() => _OrnivaAppState();
}

class _OrnivaAppState extends State<OrnivaApp> {
  late final OrnivaProvider _provider;
  late final bool _ownsProvider;
  late _LaunchStage _stage;
  int _selectedIndex = AppRoutes.homeIndex;
  int _previousIndex = AppRoutes.homeIndex;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? OrnivaProvider();
    _stage = widget.showSplash ? _LaunchStage.splash : _LaunchStage.main;
    _provider.initialize();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  Future<void> _onSplashFinished() async {
    if (!_provider.isInitialized) {
      await _provider.initialize();
    }
    if (!mounted) return;
    setState(() {
      _stage = _provider.hasCompletedOnboarding
          ? _LaunchStage.main
          : _LaunchStage.onboarding;
    });
  }

  Future<void> _onOnboardingFinished() async {
    await _provider.completeOnboarding();
    if (!mounted) return;
    setState(() => _stage = _LaunchStage.main);
  }

  void _navigateTo(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = index;
    });
  }

  Widget _buildDestination(int index) {
    return switch (index) {
      AppRoutes.homeIndex => DashboardScreen(
          key: const ValueKey(AppRoutes.homeIndex),
          onExploreLearn: () => _navigateTo(AppRoutes.exploreIndex),
          onOpenDesign: () => _navigateTo(AppRoutes.designIndex),
        ),
      AppRoutes.exploreIndex => LearnScreen(
          key: const ValueKey(AppRoutes.exploreIndex),
          onOpenDesign: () => _navigateTo(AppRoutes.designIndex),
        ),
      AppRoutes.designIndex => const DesignScreen(
          key: ValueKey(AppRoutes.designIndex),
        ),
      AppRoutes.savedIndex => SavedScreen(
          key: const ValueKey(AppRoutes.savedIndex),
          onExplore: () => _navigateTo(AppRoutes.exploreIndex),
          onOpenDesign: () => _navigateTo(AppRoutes.designIndex),
        ),
      AppRoutes.profileIndex => const ProfileScreen(
          key: ValueKey(AppRoutes.profileIndex),
        ),
      _ => DashboardScreen(
          key: const ValueKey(AppRoutes.homeIndex),
          onExploreLearn: () => _navigateTo(AppRoutes.exploreIndex),
          onOpenDesign: () => _navigateTo(AppRoutes.designIndex),
        ),
    };
  }

  Widget _buildStage() {
    final movingForward = _selectedIndex >= _previousIndex;

    return switch (_stage) {
      _LaunchStage.splash => SplashScreen(
          key: const ValueKey('stage-splash'),
          onFinished: _onSplashFinished,
        ),
      _LaunchStage.onboarding => OnboardingScreen(
          key: const ValueKey('stage-onboarding'),
          onFinished: _onOnboardingFinished,
        ),
      _LaunchStage.main => Scaffold(
          key: const ValueKey('stage-main'),
          extendBody: false,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final offsetBegin = Offset(
                movingForward ? 0.04 : -0.04,
                0,
              );
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: offsetBegin,
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: _buildDestination(_selectedIndex),
          ),
          bottomNavigationBar: OrnivaBottomNav(
            selectedIndex: _selectedIndex,
            onSelected: _navigateTo,
          ),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return OrnivaScope(
      provider: _provider,
      child: ListenableBuilder(
        listenable: _provider,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildLight(
              useClassicSerif: _provider.userPreferences.useClassicSerif,
            ),
            darkTheme: AppTheme.buildDark(
              useClassicSerif: _provider.userPreferences.useClassicSerif,
            ),
            themeMode: _provider.themeMode,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(_provider.userPreferences.fontScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _buildStage(),
            ),
          );
        },
      ),
    );
  }
}
