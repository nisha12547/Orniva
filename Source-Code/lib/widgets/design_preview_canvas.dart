import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';

/// Real-time velvet display preview rendering metal, stone, beads, pendant,
/// surface pattern, and decorative elements dynamically.
class DesignPreviewCanvas extends StatelessWidget {
  const DesignPreviewCanvas({
    super.key,
    required this.designName,
    required this.pieceType,
    required this.craftStyle,
    required this.metal,
    required this.gemstone,
    required this.bead,
    required this.pendant,
    required this.pattern,
    required this.decorations,
    required this.motif,
  });

  final String designName;
  final String pieceType;
  final String craftStyle;
  final JewelleryOption metal;
  final JewelleryOption gemstone;
  final JewelleryOption bead;
  final String pendant;
  final String pattern;
  final Set<String> decorations;
  final String motif;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayName = designName.trim().isEmpty
        ? 'Untitled $craftStyle $pieceType'
        : designName.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
      child: Container(
        height: 278,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.08,
            colors: [
              Color(0xFF4B1420),
              Color(0xFF270B12),
              Color(0xFF14070A),
            ],
          ),
          border: Border.all(
            color: AppColors.goldLight.withValues(alpha: 0.45),
            width: 1.4,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 58, top: 24),
                child: CustomPaint(
                  painter: _JewellerySketchPainter(
                    pieceType: pieceType,
                    metalColor: metal.swatch,
                    gemColor: gemstone.swatch,
                    beadColor: bead.id == 'none' ? null : bead.swatch,
                    pendant: pendant,
                    pattern: pattern,
                    decorations: decorations,
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              child: const _OverlayPill(
                icon: Icons.auto_awesome_rounded,
                label: 'LIVE PREVIEW',
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: _OverlayPill(label: '$pattern • $pendant'),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.md,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.creamBackground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${metal.label} • ${gemstone.label} • ${bead.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.goldSoft.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _SwatchDot(color: metal.swatch),
                      const SizedBox(width: 5),
                      _SwatchDot(color: gemstone.swatch),
                      if (bead.id != 'none') ...[
                        const SizedBox(width: 5),
                        _SwatchDot(color: bead.swatch),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayPill extends StatelessWidget {
  const _OverlayPill({this.icon, required this.label});

  final IconData? icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: AppColors.goldLight),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: AppColors.goldSoft,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white70, width: 1.3),
      ),
    );
  }
}

class _JewellerySketchPainter extends CustomPainter {
  const _JewellerySketchPainter({
    required this.pieceType,
    required this.metalColor,
    required this.gemColor,
    required this.beadColor,
    required this.pendant,
    required this.pattern,
    required this.decorations,
  });

  final String pieceType;
  final Color metalColor;
  final Color gemColor;
  final Color? beadColor;
  final String pendant;
  final String pattern;
  final Set<String> decorations;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final metalStroke = Paint()
      ..color = metalColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fineMetal = Paint()
      ..color = metalColor.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final gemFill = Paint()..color = gemColor;
    final beadPaint = beadColor == null ? null : (Paint()..color = beadColor!);
    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.45);

    // Optional decorative Halo Frame behind the piece
    if (decorations.contains('Halo Frame')) {
      final haloPaint = Paint()
        ..color = metalColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(c, 78, haloPaint);
      canvas.drawCircle(c, 88, haloPaint..color = metalColor.withValues(alpha: 0.14));
    }

    // Optional Royal Crest arch above the piece
    if (decorations.contains('Royal Crest')) {
      final crest = Path()
        ..moveTo(c.dx - 28, c.dy - 68)
        ..quadraticBezierTo(c.dx, c.dy - 92, c.dx + 28, c.dy - 68);
      canvas.drawPath(crest, fineMetal..strokeWidth = 2.4);
      canvas.drawCircle(Offset(c.dx, c.dy - 82), 4.5, Paint()..color = gemColor);
    }

    switch (pieceType) {
      case 'Necklace':
      case 'Choker':
        final depth = pieceType == 'Choker' ? 38.0 : 66.0;
        final spread = pieceType == 'Choker' ? 76.0 : 90.0;
        final arc = Path()
          ..moveTo(c.dx - spread, c.dy - 34)
          ..quadraticBezierTo(c.dx, c.dy + depth, c.dx + spread, c.dy - 34);
        canvas.drawPath(arc, metalStroke);

        if (decorations.contains('Double Chain')) {
          final innerArc = Path()
            ..moveTo(c.dx - spread + 14, c.dy - 34)
            ..quadraticBezierTo(c.dx, c.dy + depth - 20, c.dx + spread - 14, c.dy - 34);
          canvas.drawPath(innerArc, fineMetal..strokeWidth = 2.2);
        }

        _drawPatternOnArc(canvas, c, spread, depth, -34);

        for (var i = -3; i <= 3; i++) {
          final t = (i + 3) / 6;
          final x = _quadBezier(c.dx - spread, c.dx, c.dx + spread, t);
          final y = _quadBezier(c.dy - 34, c.dy + depth, c.dy - 34, t);
          canvas.drawCircle(Offset(x, y), 10, Paint()..color = metalColor);
          canvas.drawCircle(Offset(x, y), 6.2, gemFill);
          canvas.drawCircle(Offset(x - 1.5, y - 1.8), 1.6, highlight);
          if (beadPaint != null) {
            canvas.drawCircle(Offset(x, y + 13), 3.3, beadPaint);
          }
        }

        _drawPendant(
          canvas,
          Offset(c.dx, c.dy + (pieceType == 'Choker' ? 30 : 46)),
          1.0,
          beadPaint,
        );

      case 'Jhumka Earrings':
        for (final dx in [-48.0, 48.0]) {
          final top = Offset(c.dx + dx, c.dy - 36);
          canvas.drawCircle(top, 11, Paint()..color = metalColor);
          canvas.drawCircle(top, 6.5, gemFill);
          canvas.drawLine(Offset(top.dx, top.dy + 11), Offset(top.dx, top.dy + 26), fineMetal);

          if (decorations.contains('Double Chain')) {
            canvas.drawLine(
              Offset(top.dx - 7, top.dy + 11),
              Offset(top.dx - 11, top.dy + 26),
              fineMetal,
            );
            canvas.drawLine(
              Offset(top.dx + 7, top.dy + 11),
              Offset(top.dx + 11, top.dy + 26),
              fineMetal,
            );
          }

          final bell = Path()
            ..moveTo(top.dx - 25, top.dy + 60)
            ..quadraticBezierTo(top.dx - 21, top.dy + 24, top.dx, top.dy + 22)
            ..quadraticBezierTo(top.dx + 21, top.dy + 24, top.dx + 25, top.dy + 60)
            ..close();
          canvas.drawPath(bell, Paint()..color = metalColor);
          canvas.drawPath(bell, fineMetal);
          _drawPatternOverlay(canvas, Rect.fromLTWH(top.dx - 20, top.dy + 30, 40, 26));
          canvas.drawCircle(Offset(top.dx, top.dy + 44), 5.8, gemFill);

          if (beadPaint != null) {
            for (var i = -2; i <= 2; i++) {
              canvas.drawCircle(Offset(top.dx + i * 9, top.dy + 66), 3.6, beadPaint);
            }
          }
        }
        _drawPendant(canvas, Offset(c.dx, c.dy + 12), 0.72, beadPaint);

      case 'Bangle':
        canvas.drawCircle(c, 58, metalStroke..strokeWidth = 14);
        if (decorations.contains('Double Chain')) {
          canvas.drawCircle(c, 42, fineMetal..strokeWidth = 2.4);
        }
        _drawPatternOnCircle(canvas, c, 58);
        for (var i = 0; i < 8; i++) {
          final angle = (i * math.pi) / 4;
          final p = Offset(c.dx + math.cos(angle) * 58, c.dy + math.sin(angle) * 58);
          canvas.drawCircle(p, 6.5, gemFill);
          canvas.drawCircle(Offset(p.dx - 1.5, p.dy - 1.8), 1.6, highlight);
          if (beadPaint != null && i.isOdd) {
            final bp = Offset(c.dx + math.cos(angle) * 70, c.dy + math.sin(angle) * 70);
            canvas.drawCircle(bp, 3.3, beadPaint);
          }
        }
        _drawPendant(canvas, Offset(c.dx, c.dy - 58), 0.75, beadPaint);

      case 'Ring':
        canvas.drawCircle(Offset(c.dx, c.dy + 14), 42, metalStroke..strokeWidth = 10);
        if (decorations.contains('Double Chain')) {
          canvas.drawCircle(Offset(c.dx, c.dy + 14), 32, fineMetal..strokeWidth = 1.8);
        }
        _drawPatternOnCircle(canvas, Offset(c.dx, c.dy + 14), 42);
        _drawPendant(canvas, Offset(c.dx, c.dy - 28), 1.1, beadPaint);

      case 'Anklet':
        final curve = Path()
          ..moveTo(c.dx - 90, c.dy - 8)
          ..quadraticBezierTo(c.dx, c.dy + 34, c.dx + 90, c.dy - 8);
        canvas.drawPath(curve, metalStroke..strokeWidth = 5);
        if (decorations.contains('Double Chain')) {
          final lower = Path()
            ..moveTo(c.dx - 82, c.dy + 4)
            ..quadraticBezierTo(c.dx, c.dy + 44, c.dx + 82, c.dy + 4);
          canvas.drawPath(lower, fineMetal..strokeWidth = 2.0);
        }
        _drawPatternOnArc(canvas, c, 90, 34, -8);
        for (var i = -4; i <= 4; i++) {
          final t = (i + 4) / 8;
          final x = _quadBezier(c.dx - 90, c.dx, c.dx + 90, t);
          final y = _quadBezier(c.dy - 8, c.dy + 34, c.dy - 8, t);
          canvas.drawCircle(Offset(x, y), 6, Paint()..color = metalColor);
          if (i.isEven) canvas.drawCircle(Offset(x, y), 3.4, gemFill);
          if (beadPaint != null) {
            canvas.drawCircle(Offset(x, y + 12), 3.8, beadPaint);
          }
        }
        _drawPendant(canvas, Offset(c.dx, c.dy + 36), 0.72, beadPaint);

      case 'Waist Belt':
        final band = Rect.fromCenter(center: c, width: 196, height: 30);
        canvas.drawRRect(
          RRect.fromRectAndRadius(band, const Radius.circular(15)),
          Paint()..color = metalColor,
        );
        if (decorations.contains('Double Chain')) {
          final upper = Path()
            ..moveTo(c.dx - 88, c.dy - 14)
            ..quadraticBezierTo(c.dx, c.dy - 26, c.dx + 88, c.dy - 14);
          canvas.drawPath(upper, fineMetal..strokeWidth = 2.0);
        }
        _drawPatternOverlay(canvas, band.deflate(4));
        for (var i = -3; i <= 3; i++) {
          final p = Offset(c.dx + i * 25, c.dy);
          final r = i == 0 ? 11.0 : 6.0;
          canvas.drawCircle(p, r + 3, Paint()..color = metalColor);
          canvas.drawCircle(p, r, gemFill);
          if (beadPaint != null) {
            canvas.drawCircle(Offset(p.dx, c.dy + 22), i == 0 ? 4.2 : 2.9, beadPaint);
          }
        }
        _drawPendant(canvas, Offset(c.dx, c.dy + 28), 0.85, beadPaint);

      case 'Maang Tikka':
        canvas.drawLine(Offset(c.dx, c.dy - 64), Offset(c.dx, c.dy - 8), fineMetal..strokeWidth = 2.8);
        if (decorations.contains('Double Chain')) {
          canvas.drawLine(Offset(c.dx - 8, c.dy - 60), Offset(c.dx - 2, c.dy - 8), fineMetal..strokeWidth = 1.6);
          canvas.drawLine(Offset(c.dx + 8, c.dy - 60), Offset(c.dx + 2, c.dy - 8), fineMetal..strokeWidth = 1.6);
        }
        if (beadPaint != null) {
          for (var y = -54.0; y <= -22.0; y += 14.0) {
            canvas.drawCircle(Offset(c.dx, c.dy + y), 3.6, beadPaint);
          }
        }
        _drawPendant(canvas, Offset(c.dx, c.dy + 16), 1.35, beadPaint);

      default:
        _drawPendant(canvas, c, 1.3, beadPaint);
    }

    // Optional Side Pearls accent clusters
    if (decorations.contains('Side Pearls')) {
      final spPaint = Paint()..color = const Color(0xFFF6EFE4);
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(Offset(c.dx + side * 96, c.dy - 6), 4.2, spPaint);
        canvas.drawCircle(Offset(c.dx + side * 106, c.dy + 4), 3.2, spPaint);
        canvas.drawCircle(Offset(c.dx + side * 96, c.dy + 14), 2.8, spPaint);
      }
    }

    // Optional Sparkles
    if (decorations.contains('Sparkles')) {
      for (final offset in [
        Offset(c.dx - 78, c.dy - 54),
        Offset(c.dx + 82, c.dy - 48),
        Offset(c.dx - 64, c.dy + 56),
        Offset(c.dx + 72, c.dy + 48),
      ]) {
        _drawSparkle(canvas, offset, 8.5);
      }
    }
  }

  void _drawPendant(
    Canvas canvas,
    Offset center,
    double scale,
    Paint? beadPaint,
  ) {
    if (pendant == 'None') return;
    final metalFill = Paint()..color = metalColor;
    final gemFill = Paint()..color = gemColor;
    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.45);
    final r = 18 * scale;

    switch (pendant) {
      case 'Lotus Drop':
        for (final angle in [-0.55, 0.0, 0.55]) {
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(0, -r * 0.2), width: r * 0.72, height: r * 1.45),
            metalFill,
          );
          canvas.restore();
        }
        canvas.drawCircle(center, r * 0.52, gemFill);
      case 'Teardrop':
        final drop = Path()
          ..moveTo(center.dx, center.dy - r)
          ..quadraticBezierTo(center.dx + r * 0.9, center.dy + r * 0.4, center.dx, center.dy + r)
          ..quadraticBezierTo(center.dx - r * 0.9, center.dy + r * 0.4, center.dx, center.dy - r)
          ..close();
        canvas.drawPath(drop, metalFill);
        canvas.drawCircle(Offset(center.dx, center.dy + r * 0.25), r * 0.45, gemFill);
      case 'Crescent':
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: r * 0.9),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = metalColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7 * scale
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(center.dx, center.dy + r * 0.1), r * 0.4, gemFill);
      case 'Diamond':
        final d = Path()
          ..moveTo(center.dx, center.dy - r)
          ..lineTo(center.dx + r * 0.92, center.dy)
          ..lineTo(center.dx, center.dy + r)
          ..lineTo(center.dx - r * 0.92, center.dy)
          ..close();
        canvas.drawPath(d, metalFill);
        canvas.drawCircle(center, r * 0.48, gemFill);
      case 'Temple Coin':
        canvas.drawCircle(center, r * 0.95, metalFill);
        canvas.drawCircle(
          center,
          r * 0.72,
          Paint()
            ..color = Colors.black26
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(center, r * 0.42, gemFill);
    }

    canvas.drawCircle(Offset(center.dx - r * 0.15, center.dy - r * 0.15), r * 0.14, highlight);
    if (beadPaint != null) {
      canvas.drawCircle(Offset(center.dx, center.dy + r + 5), 3.8 * scale, beadPaint);
    }
  }

  void _drawPatternOnArc(
    Canvas canvas,
    Offset c,
    double spread,
    double depth,
    double topOffset,
  ) {
    if (pattern == 'Smooth') return;
    final pPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.6);

    for (var i = 1; i < 16; i++) {
      final t = i / 16;
      final x = _quadBezier(c.dx - spread, c.dx, c.dx + spread, t);
      final y = _quadBezier(c.dy + topOffset, c.dy + depth, c.dy + topOffset, t);
      if (pattern == 'Beaded Rim') {
        canvas.drawCircle(Offset(x, y - 6), 1.8, dotPaint);
      } else if (pattern == 'Filigree') {
        canvas.drawCircle(Offset(x, y - 4), 3.2, pPaint);
      } else if (pattern == 'Engraved') {
        canvas.drawLine(Offset(x - 3, y - 4), Offset(x + 3, y + 4), pPaint);
      } else if (pattern == 'Braided') {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, y), width: 8, height: 6),
          0,
          math.pi,
          false,
          pPaint,
        );
      }
    }
  }

  void _drawPatternOnCircle(Canvas canvas, Offset c, double radius) {
    if (pattern == 'Smooth') return;
    final pPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.62);
    final steps = pattern == 'Beaded Rim' ? 24 : 16;
    for (var i = 0; i < steps; i++) {
      final a = (i * 2 * math.pi) / steps;
      final p = Offset(c.dx + math.cos(a) * radius, c.dy + math.sin(a) * radius);
      if (pattern == 'Beaded Rim') {
        canvas.drawCircle(p, 1.8, dotPaint);
      } else if (pattern == 'Filigree') {
        canvas.drawCircle(p, 3.6, pPaint);
      } else if (pattern == 'Engraved') {
        final p2 = Offset(c.dx + math.cos(a) * (radius + 6), c.dy + math.sin(a) * (radius + 6));
        canvas.drawLine(p, p2, pPaint);
      } else if (pattern == 'Braided') {
        canvas.drawArc(
          Rect.fromCircle(center: p, radius: 4),
          a,
          math.pi,
          false,
          pPaint,
        );
      }
    }
  }

  void _drawPatternOverlay(Canvas canvas, Rect rect) {
    if (pattern == 'Smooth') return;
    final pPaint = Paint()
      ..color = Colors.black26
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final count = 6;
    for (var i = 1; i < count; i++) {
      final x = rect.left + (rect.width * i) / count;
      if (pattern == 'Beaded Rim') {
        canvas.drawCircle(Offset(x, rect.top + 3), 1.6, Paint()..color = Colors.white54);
        canvas.drawCircle(Offset(x, rect.bottom - 3), 1.6, Paint()..color = Colors.white54);
      } else if (pattern == 'Filigree') {
        canvas.drawCircle(Offset(x, rect.center.dy), 4.5, pPaint);
      } else if (pattern == 'Engraved') {
        canvas.drawLine(Offset(x - 4, rect.top), Offset(x + 4, rect.bottom), pPaint);
      } else if (pattern == 'Braided') {
        canvas.drawLine(Offset(x - 3, rect.top), Offset(x + 3, rect.bottom), pPaint);
        canvas.drawLine(Offset(x + 3, rect.top), Offset(x - 3, rect.bottom), pPaint);
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius) {
    final p = Paint()
      ..color = AppColors.goldSoft.withValues(alpha: 0.9)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      p,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      p,
    );
    canvas.drawCircle(center, 2.0, Paint()..color = Colors.white);
  }

  double _quadBezier(double p0, double p1, double p2, double t) {
    final inv = 1 - t;
    return inv * inv * p0 + 2 * inv * t * p1 + t * t * p2;
  }

  @override
  bool shouldRepaint(covariant _JewellerySketchPainter oldDelegate) {
    return oldDelegate.pieceType != pieceType ||
        oldDelegate.metalColor != metalColor ||
        oldDelegate.gemColor != gemColor ||
        oldDelegate.beadColor != beadColor ||
        oldDelegate.pendant != pendant ||
        oldDelegate.pattern != pattern ||
        !setEquals(oldDelegate.decorations, decorations);
  }
}
