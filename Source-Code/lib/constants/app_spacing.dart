import 'package:material_ui/material_ui.dart';

/// Shared spacing, corner radius, and responsive breakpoint tokens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 22;
  static const double radiusHero = 26;

  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 900;
  static const double maxContentWidth = 820;

  static bool isWide(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= compactBreakpoint;
  }

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expandedBreakpoint) return xxxl;
    if (width >= compactBreakpoint) return xxl;
    return xl;
  }
}
