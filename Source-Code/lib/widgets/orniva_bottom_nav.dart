import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../routes/app_routes.dart';

class OrnivaNavItem {
  const OrnivaNavItem({
    required this.index,
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.selectedIcon,
  });

  final int index;
  final String label;
  final String tooltip;
  final IconData icon;
  final IconData selectedIcon;
}

/// Modern 5-section bottom navigation bar with a prominent centered Design Studio button.
class OrnivaBottomNav extends StatelessWidget {
  const OrnivaBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const List<OrnivaNavItem> _leftItems = [
    OrnivaNavItem(
      index: AppRoutes.homeIndex,
      label: 'Home',
      tooltip: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    OrnivaNavItem(
      index: AppRoutes.exploreIndex,
      label: 'Explore',
      tooltip: 'Explore',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
    ),
  ];

  static const List<OrnivaNavItem> _rightItems = [
    OrnivaNavItem(
      index: AppRoutes.savedIndex,
      label: 'Saved',
      tooltip: 'Saved Collection',
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
    ),
    OrnivaNavItem(
      index: AppRoutes.profileIndex,
      label: 'Profile',
      tooltip: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isStudioSelected = selectedIndex == AppRoutes.designIndex;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Align(
          heightFactor: 1,
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.45)
                            : AppColors.maroonDeep.withValues(alpha: 0.10),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      for (final item in _leftItems)
                        Expanded(
                          child: _SideNavButton(
                            item: item,
                            selected: selectedIndex == item.index,
                            onTap: () => onSelected(item.index),
                          ),
                        ),
                      // Reserved center slot under the elevated Design Studio button
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelected(AppRoutes.designIndex),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  'Design Studio',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: isStudioSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: isStudioSelected
                                            ? (isDark ? AppColors.goldLight : AppColors.maroon)
                                            : colors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      for (final item in _rightItems)
                        Expanded(
                          child: _SideNavButton(
                            item: item,
                            selected: selectedIndex == item.index,
                            onTap: () => onSelected(item.index),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: -20,
                  child: Semantics(
                    button: true,
                    selected: isStudioSelected,
                    label: 'Design Studio',
                    child: Tooltip(
                      message: 'Design Studio',
                      child: GestureDetector(
                        onTap: () => onSelected(AppRoutes.designIndex),
                        child: AnimatedScale(
                          scale: isStudioSelected ? 1.07 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: isStudioSelected
                                    ? const [
                                        AppColors.goldLight,
                                        AppColors.gold,
                                        AppColors.maroon,
                                      ]
                                    : const [
                                        AppColors.maroon,
                                        AppColors.maroonDeep,
                                      ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: isStudioSelected
                                    ? AppColors.goldSoft
                                    : (isDark
                                        ? AppColors.goldLight.withValues(alpha: 0.75)
                                        : AppColors.creamBackground),
                                width: isStudioSelected ? 3 : 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isStudioSelected
                                          ? AppColors.gold
                                          : AppColors.maroon)
                                      .withValues(alpha: isDark ? 0.5 : 0.35),
                                  blurRadius: isStudioSelected ? 18 : 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(
                              isStudioSelected
                                  ? Icons.auto_awesome_rounded
                                  : Icons.auto_awesome_outlined,
                              color: isStudioSelected
                                  ? AppColors.maroonDeep
                                  : AppColors.goldSoft,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _SideNavButton extends StatelessWidget {
  const _SideNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final OrnivaNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.goldLight : AppColors.maroon;
    final inactiveColor = colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: item.tooltip,
      child: Tooltip(
        message: item.tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.secondaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    size: 22,
                    color: selected ? activeColor : inactiveColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? activeColor : inactiveColor,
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
