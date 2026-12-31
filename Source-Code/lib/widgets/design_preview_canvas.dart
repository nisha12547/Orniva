import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';

/// Interactive real-time velvet preview box rendering the user's custom jewellery concept.
class DesignPreviewCanvas extends StatelessWidget {
  const DesignPreviewCanvas({
    super.key,
    required this.designName,
    required this.pieceType,
    required this.craftStyle,
    required this.metal,
    required this.gemstone,
    required this.motif,
  });

  final String designName;
  final String pieceType;
  final String craftStyle;
  final JewelleryOption metal;
  final JewelleryOption gemstone;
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
        height: 256,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.05,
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
                padding: const EdgeInsets.only(bottom: 48, top: 18),
                child: CustomPaint(
                  painter: _JewellerySketchPainter(
                    pieceType: pieceType,
                    metalColor: metal.swatch,
                    gemColor: gemstone.swatch,
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              child: _OverlayPill(
                icon: Icons.auto_awesome_rounded,
                label: 'LIVE PREVIEW',
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: _OverlayPill(label: '$craftStyle • $motif'),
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
                          '${metal.label}  •  ${gemstone.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.goldSoft.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _SwatchDot(color: metal.swatch),
                      const SizedBox(width: 6),
                      _SwatchDot(color: gemstone.swatch),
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
        color: Colors.black.withValues(alpha: 0.36),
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
              letterSpacing: 0.8,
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
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white70, width: 1.4),
      ),
    );
  }
}

class _JewellerySketchPainter extends CustomPainter {
  const _JewellerySketchPainter({
    required this.pieceType,
    required this.metalColor,
    required this.gemColor,
  });

  final String pieceType;
  final Color metalColor;
  final Color gemColor;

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
      ..color = metalColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final gemFill = Paint()..color = gemColor;
    final pearlFill = Paint()..color = const Color(0xFFF6EFE4);
    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.45);

    switch (pieceType) {
      case 'Necklace':
      case 'Choker':
        final depth = pieceType == 'Choker' ? 38.0 : 66.0;
        final spread = pieceType == 'Choker' ? 76.0 : 88.0;
        final arc = Path()
          ..moveTo(c.dx - spread, c.dy - 36)
          ..quadraticBezierTo(c.dx, c.dy + depth, c.dx + spread, c.dy - 36);
        canvas.drawPath(arc, metalStroke);

        // Inner bead links & gemstones along the curve
        for (var i = -3; i <= 3; i++) {
          final t = (i + 3) / 6;
          final x = _quadBezier(c.dx - spread, c.dx, c.dx + spread, t);
          final y = _quadBezier(c.dy - 36, c.dy + depth, c.dy - 36, t);
          canvas.drawCircle(Offset(x, y), 10, Paint()..color = metalColor);
          canvas.drawCircle(Offset(x, y), 6.2, gemFill);
          canvas.drawCircle(Offset(x - 1.5, y - 1.8), 1.6, highlight);
          canvas.drawCircle(Offset(x, y + 13), 3.0, pearlFill);
        }

        // Pendant centerpiece
        final pendantCenter = Offset(c.dx, c.dy + (pieceType == 'Choker' ? 28 : 44));
        canvas.drawCircle(pendantCenter, 16, Paint()..color = metalColor);
        canvas.drawCircle(pendantCenter, 10.5, gemFill);
        canvas.drawCircle(
          Offset(pendantCenter.dx - 2.5, pendantCenter.dy - 3),
          2.6,
          highlight,
        );
        canvas.drawCircle(Offset(pendantCenter.dx, pendantCenter.dy + 20), 4, pearlFill);

      case 'Jhumka Earrings':
        for (final dx in [-46.0, 46.0]) {
          final top = Offset(c.dx + dx, c.dy - 36);
          canvas.drawCircle(top, 11, Paint()..color = metalColor);
          canvas.drawCircle(top, 6.5, gemFill);
          canvas.drawLine(Offset(top.dx, top.dy + 11), Offset(top.dx, top.dy + 26), fineMetal);

          final bell = Path()
            ..moveTo(top.dx - 24, top.dy + 60)
            ..quadraticBezierTo(top.dx - 20, top.dy + 26, top.dx, top.dy + 24)
            ..quadraticBezierTo(top.dx + 20, top.dy + 26, top.dx + 24, top.dy + 60)
            ..close();
          canvas.drawPath(bell, Paint()..color = metalColor);
          canvas.drawPath(bell, fineMetal);
          canvas.drawCircle(Offset(top.dx, top.dy + 44), 5.5, gemFill);

          for (var i = -2; i <= 2; i++) {
            canvas.drawCircle(Offset(top.dx + i * 9, top.dy + 66), 3.5, pearlFill);
          }
        }

      case 'Bangle':
        canvas.drawCircle(c, 58, metalStroke..strokeWidth = 14);
        canvas.drawCircle(c, 58, fineMetal..color = Colors.black26);
        for (var i = 0; i < 8; i++) {
          final angle = (i * math.pi) / 4;
          final p = Offset(c.dx + math.cos(angle) * 58, c.dy + math.sin(angle) * 58);
          canvas.drawCircle(p, 6.5, gemFill);
          canvas.drawCircle(Offset(p.dx - 1.5, p.dy - 1.8), 1.6, highlight);
        }

      case 'Ring':
        canvas.drawCircle(Offset(c.dx, c.dy + 12), 42, metalStroke..strokeWidth = 10);
        final crownCenter = Offset(c.dx, c.dy - 30);
        final crown = Path()
          ..moveTo(crownCenter.dx, crownCenter.dy - 22)
          ..lineTo(crownCenter.dx + 22, crownCenter.dy)
          ..lineTo(crownCenter.dx, crownCenter.dy + 22)
          ..lineTo(crownCenter.dx - 22, crownCenter.dy)
          ..close();
        canvas.drawPath(crown, Paint()..color = metalColor);
        canvas.drawCircle(crownCenter, 11.5, gemFill);
        canvas.drawCircle(Offset(crownCenter.dx - 3, crownCenter.dy - 3), 2.8, highlight);

      case 'Anklet':
        final curve = Path()
          ..moveTo(c.dx - 88, c.dy - 8)
          ..quadraticBezierTo(c.dx, c.dy + 34, c.dx + 88, c.dy - 8);
        canvas.drawPath(curve, metalStroke..strokeWidth = 5);
        for (var i = -4; i <= 4; i++) {
          final t = (i + 4) / 8;
          final x = _quadBezier(c.dx - 88, c.dx, c.dx + 88, t);
          final y = _quadBezier(c.dy - 8, c.dy + 34, c.dy - 8, t);
          canvas.drawCircle(Offset(x, y), 6, Paint()..color = metalColor);
          canvas.drawCircle(Offset(x, y + 11), 3.8, i.isEven ? gemFill : pearlFill);
        }

      case 'Waist Belt':
        final band = Rect.fromCenter(center: c, width: 190, height: 28);
        canvas.drawRRect(
          RRect.fromRectAndRadius(band, const Radius.circular(14)),
          Paint()..color = metalColor,
        );
        for (var i = -3; i <= 3; i++) {
          final p = Offset(c.dx + i * 24, c.dy);
          final r = i == 0 ? 11.0 : 6.0;
          canvas.drawCircle(p, r + 3, Paint()..color = metalColor);
          canvas.drawCircle(p, r, gemFill);
          canvas.drawCircle(Offset(p.dx, c.dy + 20), i == 0 ? 4.2 : 2.8, pearlFill);
        }

      case 'Maang Tikka':
        canvas.drawLine(Offset(c.dx, c.dy - 66), Offset(c.dx, c.dy - 6), fineMetal..strokeWidth = 2.8);
        for (var y = -56.0; y <= -20.0; y += 14.0) {
          canvas.drawCircle(Offset(c.dx, c.dy + y), 3.4, pearlFill);
        }
        final disc = Offset(c.dx, c.dy + 16);
        canvas.drawCircle(disc, 26, Paint()..color = metalColor);
        canvas.drawCircle(disc, 17, gemFill);
        canvas.drawCircle(Offset(disc.dx - 4, disc.dy - 4), 3.8, highlight);
        for (var i = -2; i <= 2; i++) {
          final a = math.pi / 2 + i * 0.4;
          canvas.drawCircle(
            Offset(disc.dx + math.cos(a) * 32, disc.dy + math.sin(a) * 32),
            3.5,
            pearlFill,
          );
        }

      default:
        canvas.drawCircle(c, 40, Paint()..color = metalColor);
        canvas.drawCircle(c, 22, gemFill);
    }
  }

  double _quadBezier(double p0, double p1, double p2, double t) {
    final inv = 1 - t;
    return inv * inv * p0 + 2 * inv * t * p1 + t * t * p2;
  }

  @override
  bool shouldRepaint(covariant _JewellerySketchPainter oldDelegate) {
    return oldDelegate.pieceType != pieceType ||
        oldDelegate.metalColor != metalColor ||
        oldDelegate.gemColor != gemColor;
  }
}
