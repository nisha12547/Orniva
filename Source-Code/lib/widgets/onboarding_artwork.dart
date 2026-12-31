import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

enum OnboardingArtworkType { explore, learn, design }

/// Bespoke jewellery-inspired vector illustrations for the 3 onboarding screens.
class OnboardingArtwork extends StatelessWidget {
  const OnboardingArtwork({
    super.key,
    required this.type,
    this.size = 188,
  });

  final OnboardingArtworkType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _HaloPainter(isDark: isDark, type: type),
          ),
          Icon(
            switch (type) {
              OnboardingArtworkType.explore => Icons.explore_rounded,
              OnboardingArtworkType.learn => Icons.menu_book_rounded,
              OnboardingArtworkType.design => Icons.auto_awesome_rounded,
            },
            size: size * 0.30,
            color: isDark ? AppColors.goldLight : AppColors.maroon,
          ),
        ],
      ),
    );
  }
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter({required this.isDark, required this.type});

  final bool isDark;
  final OnboardingArtworkType type;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    final primaryRing = isDark ? AppColors.goldLight : AppColors.gold;
    final secondaryAccent = isDark ? AppColors.maroonDarkPrimary : AppColors.maroon;

    // Soft layered medallion backdrop
    canvas.drawCircle(
      center,
      r * 0.86,
      Paint()
        ..shader = RadialGradient(
          colors: isDark
              ? [
                  AppColors.maroonDarkContainer.withValues(alpha: 0.9),
                  AppColors.goldDarkContainer.withValues(alpha: 0.55),
                ]
              : [
                  AppColors.goldSoft.withValues(alpha: 0.95),
                  AppColors.maroonSoft.withValues(alpha: 0.72),
                ],
        ).createShader(Rect.fromCircle(center: center, radius: r * 0.86)),
    );

    // Outer filigree ring
    canvas.drawCircle(
      center,
      r * 0.92,
      Paint()
        ..color = primaryRing.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Inner framed bezel
    canvas.drawCircle(
      center,
      r * 0.62,
      Paint()
        ..color = (isDark ? AppColors.velvetSurface : AppColors.ivorySurface)
            .withValues(alpha: 0.88),
    );
    canvas.drawCircle(
      center,
      r * 0.62,
      Paint()
        ..color = primaryRing.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    switch (type) {
      case OnboardingArtworkType.explore:
        // 8-point compass & pearl drops representing regional heritage crafts
        final gemPaint = Paint()..color = secondaryAccent;
        for (var i = 0; i < 8; i++) {
          final angle = (i * math.pi) / 4;
          final pos = Offset(
            center.dx + math.cos(angle) * r * 0.76,
            center.dy + math.sin(angle) * r * 0.76,
          );
          canvas.drawCircle(pos, i.isEven ? 5.2 : 3.2, i.isEven ? gemPaint : (Paint()..color = primaryRing));
        }
      case OnboardingArtworkType.learn:
        // Subtle twin scalloped arches evoking royal manuscript pages
        final archPaint = Paint()
          ..color = secondaryAccent.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        final diamond = Path()
          ..moveTo(center.dx, center.dy - r * 0.79)
          ..lineTo(center.dx + r * 0.79, center.dy)
          ..lineTo(center.dx, center.dy + r * 0.79)
          ..lineTo(center.dx - r * 0.79, center.dy)
          ..close();
        canvas.drawPath(diamond, archPaint);
      case OnboardingArtworkType.design:
        // Floating gemstone palette dots around the studio emblem
        const palette = [
          Color(0xFF9B1B30), // Kemp ruby
          Color(0xFF1E7B4F), // Emerald
          Color(0xFFE0B84C), // Gold foil
          Color(0xFF28A3A8), // Firoza
          Color(0xFFF3ECE1), // Basra pearl
          Color(0xFFB37D4E), // Temple matte gold
        ];
        for (var i = 0; i < palette.length; i++) {
          final angle = -math.pi / 2 + (i * 2 * math.pi) / palette.length;
          final pos = Offset(
            center.dx + math.cos(angle) * r * 0.76,
            center.dy + math.sin(angle) * r * 0.76,
          );
          canvas.drawCircle(pos, 7.0, Paint()..color = palette[i]);
          canvas.drawCircle(
            pos,
            7.0,
            Paint()
              ..color = primaryRing
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3,
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant _HaloPainter oldDelegate) {
    return oldDelegate.isDark != isDark || oldDelegate.type != type;
  }
}
