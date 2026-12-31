import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'routes/app_routes.dart';
import 'screens/dashboard_screen.dart';
import 'screens/design_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/saved_screen.dart';
import 'theme/app_theme.dart';

class OrnivaApp extends StatefulWidget {
  const OrnivaApp({super.key});

  @override
  State<OrnivaApp> createState() => _OrnivaAppState();
}

class _OrnivaAppState extends State<OrnivaApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = AppRoutes.homeIndex;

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

    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _navigateTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'Design',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }
}
