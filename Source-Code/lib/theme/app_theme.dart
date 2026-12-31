import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const Color maroonSeed = Color(0xFF7A1E2C);
  static const Color antiqueGold = Color(0xFFB8860B);
  static const Color softGold = Color(0xFFE0B84C);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: maroonSeed,
          brightness: Brightness.light,
        ).copyWith(
          secondary: antiqueGold,
          onSecondary: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF6F0),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: maroonSeed,
          brightness: Brightness.dark,
        ).copyWith(
          secondary: softGold,
          onSecondary: const Color(0xFF1F1606),
        ),
        scaffoldBackgroundColor: const Color(0xFF141010),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      );
}
