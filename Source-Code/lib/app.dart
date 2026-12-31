import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'constants/app_spacing.dart';
import 'providers/orniva_provider.dart';
import 'routes/app_routes.dart';
import 'screens/dashboard_screen.dart';
import 'screens/design_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/saved_screen.dart';
import 'theme/app_theme.dart';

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

  static const _navDestinations = [
    (
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Home',
    ),
    (
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      label: 'Learn',
    ),
    (
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome,
      label: 'Design',
    ),
    (
      icon: Icons.bookmark_outline,
      selectedIcon: Icons.bookmark,
      label: 'Saved',
    ),
  ];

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
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onExploreLearn: () => _navigateTo(AppRoutes.learnIndex),
        onOpenDesign: () => _navigateTo(AppRoutes.designIndex),
      ),
      const LearnScreen(),
      const DesignScreen(),
      const SavedScreen(),
    ];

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
            home: Builder(
              builder: (context) {
                final isWide = AppSpacing.isWide(context);
                final colors = Theme.of(context).colorScheme;

                return Scaffold(
                  body: Row(
                    children: [
                      if (isWide) ...[
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: _navigateTo,
                          labelType: NavigationRailLabelType.all,
                          leading: Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(Icons.diamond_outlined, color: colors.onPrimary, size: 22),
                            ),
                          ),
                          destinations: _navDestinations
                              .map(
                                (item) => NavigationRailDestination(
                                  icon: Icon(item.icon),
                                  selectedIcon: Icon(item.selectedIcon),
                                  label: Text(item.label),
                                ),
                              )
                              .toList(),
                        ),
                        const VerticalDivider(width: 1),
                      ],
                      Expanded(
                        child: IndexedStack(index: _selectedIndex, children: destinations),
                      ),
                    ],
                  ),
                  bottomNavigationBar: isWide
                      ? null
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: colors.outlineVariant)),
                          ),
                          child: NavigationBar(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: _navigateTo,
                            destinations: _navDestinations
                                .map(
                                  (item) => NavigationDestination(
                                    icon: Icon(item.icon),
                                    selectedIcon: Icon(item.selectedIcon),
                                    label: item.label,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
