import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

abstract final class AppTheme {
  static const List<String> _displayFontFallback = [
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  static ThemeData get light => buildLight();

  static ThemeData buildLight({bool useClassicSerif = true}) => _buildTheme(
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.maroon,
          onPrimary: Colors.white,
          primaryContainer: AppColors.maroonSoft,
          onPrimaryContainer: AppColors.maroonDeep,
          secondary: AppColors.gold,
          onSecondary: Colors.white,
          secondaryContainer: AppColors.goldSoft,
          onSecondaryContainer: AppColors.goldDeep,
          tertiary: AppColors.goldDeep,
          onTertiary: Colors.white,
          tertiaryContainer: AppColors.creamSurfaceAlt,
          onTertiaryContainer: AppColors.inkPrimary,
          error: Color(0xFFA32626),
          onError: Colors.white,
          errorContainer: Color(0xFFFADBD8),
          onErrorContainer: Color(0xFF5A0E0E),
          surface: AppColors.ivorySurface,
          onSurface: AppColors.inkPrimary,
          onSurfaceVariant: AppColors.inkMuted,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: AppColors.ivorySurface,
          surfaceContainer: AppColors.creamSurfaceAlt,
          surfaceContainerHigh: Color(0xFFEDE1D0),
          surfaceContainerHighest: Color(0xFFE5D7C3),
          outline: AppColors.lightBorder,
          outlineVariant: Color(0xFFEBE0D1),
          shadow: Color(0x1A261C19),
          scrim: Color(0x66000000),
          inverseSurface: AppColors.velvetSurface,
          onInverseSurface: AppColors.alabasterText,
          inversePrimary: AppColors.goldLight,
        ),
        scaffoldColor: AppColors.creamBackground,
        useClassicSerif: useClassicSerif,
      );

  static ThemeData get dark => buildDark();

  static ThemeData buildDark({bool useClassicSerif = true}) => _buildTheme(
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.maroonDarkPrimary,
          onPrimary: AppColors.maroonDeep,
          primaryContainer: AppColors.maroonDarkContainer,
          onPrimaryContainer: AppColors.maroonSoft,
          secondary: AppColors.goldLight,
          onSecondary: Color(0xFF2B1F03),
          secondaryContainer: AppColors.goldDarkContainer,
          onSecondaryContainer: AppColors.goldSoft,
          tertiary: Color(0xFFD6AD7C),
          onTertiary: Color(0xFF2D1E0B),
          tertiaryContainer: Color(0xFF3A2B1D),
          onTertiaryContainer: AppColors.alabasterText,
          error: Color(0xFFF2A6A6),
          onError: Color(0xFF4F0E0E),
          errorContainer: Color(0xFF6B1E1E),
          onErrorContainer: Color(0xFFFDE4E4),
          surface: AppColors.velvetSurface,
          onSurface: AppColors.alabasterText,
          onSurfaceVariant: AppColors.sandstoneMuted,
          surfaceContainerLowest: Color(0xFF100C0C),
          surfaceContainerLow: AppColors.velvetSurface,
          surfaceContainer: AppColors.velvetSurfaceAlt,
          surfaceContainerHigh: Color(0xFF332828),
          surfaceContainerHighest: Color(0xFF3D302F),
          outline: AppColors.darkBorder,
          outlineVariant: Color(0xFF312725),
          shadow: Color(0x66000000),
          scrim: Color(0x99000000),
          inverseSurface: AppColors.creamBackground,
          onInverseSurface: AppColors.inkPrimary,
          inversePrimary: AppColors.maroon,
        ),
        scaffoldColor: AppColors.obsidianBackground,
        useClassicSerif: useClassicSerif,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldColor,
    required bool useClassicSerif,
  }) {
    final baseText = Typography.material2021(colorScheme: colorScheme).englishLike;
    final displayFallback = useClassicSerif ? _displayFontFallback : null;
    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontFamilyFallback: displayFallback,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: colorScheme.onSurface,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontFamilyFallback: displayFallback,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: colorScheme.onSurface,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontFamilyFallback: displayFallback,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: colorScheme.onSurface,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontFamilyFallback: displayFallback,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: colorScheme.onSurface,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: colorScheme.onSurface,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurfaceVariant,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        height: 1.45,
        color: colorScheme.onSurface,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        height: 1.45,
        color: colorScheme.onSurface,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        height: 1.35,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );

    final roundedButtonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldColor,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          side: BorderSide(color: colorScheme.outline, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: roundedButtonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          side: BorderSide(color: colorScheme.outline, width: 1.2),
          shape: roundedButtonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: roundedButtonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colorScheme.secondary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.secondaryContainer,
        labelStyle: textTheme.labelLarge?.copyWith(color: colorScheme.onSurface),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.secondaryContainer,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.secondaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.primary, size: 24),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusHero),
          ),
        ),
      ),
    );
  }
}
