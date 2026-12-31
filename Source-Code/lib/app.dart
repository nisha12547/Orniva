import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'providers/orniva_provider.dart';
import 'routes/app_routes.dart';
import 'screens/dashboard_screen.dart';
import 'screens/design_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/saved_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/orniva_bottom_nav.dart';

class OrnivaApp extends StatefulWidget {
  const OrnivaApp({super.key, this.provider});

  final OrnivaProvider? provider;

  @override
  State<OrnivaApp> createState() => _OrnivaAppState();
}

class _OrnivaAppState extends State<OrnivaApp> {
  late final OrnivaProvider _provider;
  late final bool _ownsProvider;
  int _selectedIndex = AppRoutes.homeIndex;
  int _previousIndex = AppRoutes.homeIndex;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? OrnivaProvider();
    _provider.initialize();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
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
      AppRoutes.exploreIndex => const LearnScreen(
          key: ValueKey(AppRoutes.exploreIndex),
        ),
      AppRoutes.designIndex => const DesignScreen(
          key: ValueKey(AppRoutes.designIndex),
        ),
      AppRoutes.savedIndex => const SavedScreen(
          key: ValueKey(AppRoutes.savedIndex),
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

  @override
  Widget build(BuildContext context) {
    final movingForward = _selectedIndex >= _previousIndex;

    return OrnivaScope(
      provider: _provider,
      child: ListenableBuilder(
        listenable: _provider,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _provider.themeMode,
            home: Scaffold(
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
          );
        },
      ),
    );
  }
}
