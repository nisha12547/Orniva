import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Reusable custom-painted ORNIVA diamond & lotus filigree emblem.
class OrnivaLogo extends StatelessWidget {
  const OrnivaLogo({
    super.key,
    this.size = 112,
    this.onDark = true,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OrnivaEmblemPainter(onDark: onDark),
      ),
    );
  }
}

class _OrnivaEmblemPainter extends CustomPainter {
  const _OrnivaEmblemPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final goldStroke = onDark ? AppColors.goldLight : AppColors.gold;
    final innerAccent = onDark ? AppColors.goldSoft : AppColors.maroon;
    final badgeFill = onDark
        ? AppColors.maroonDeep.withValues(alpha: 0.72)
        : AppColors.ivorySurface;

    // Outer subtle medallion circle
    canvas.drawCircle(center, radius * 0.96, Paint()..color = badgeFill);

    // Double filigree rings
    canvas.drawCircle(
      center,
      radius * 0.95,
      Paint()
        ..color = goldStroke.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.022,
    );
    canvas.drawCircle(
      center,
      radius * 0.84,
      Paint()
        ..color = goldStroke.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.012,
    );

    // 8 delicate gold lotus petal ticks around the ring
    final dotPaint = Paint()..color = goldStroke.withValues(alpha: 0.85);
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final dotCenter = Offset(
        center.dx + math.cos(angle) * radius * 0.895,
        center.dy + math.sin(angle) * radius * 0.895,
      );
      canvas.drawCircle(dotCenter, radius * 0.026, dotPaint);
    }

    // Outer faceted heirloom diamond frame
    final diamond = Path()
      ..moveTo(center.dx, center.dy - radius * 0.56)
      ..lineTo(center.dx + radius * 0.52, center.dy)
      ..lineTo(center.dx, center.dy + radius * 0.56)
      ..lineTo(center.dx - radius * 0.52, center.dy)
      ..close();

    final diamondFill = Paint()
      ..shader = LinearGradient(
        colors: onDark
            ? [
                AppColors.goldLight.withValues(alpha: 0.25),
                AppColors.gold.withValues(alpha: 0.12),
              ]
            : [
                AppColors.maroon.withValues(alpha: 0.12),
                AppColors.goldSoft.withValues(alpha: 0.55),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.56));
    canvas.drawPath(diamond, diamondFill);

    canvas.drawPath(
      diamond,
      Paint()
        ..color = goldStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.026
        ..strokeJoin = StrokeJoin.round,
    );

    // Inner crown diamond
    final innerDiamond = Path()
      ..moveTo(center.dx, center.dy - radius * 0.30)
      ..lineTo(center.dx + radius * 0.26, center.dy)
      ..lineTo(center.dx, center.dy + radius * 0.30)
      ..lineTo(center.dx - radius * 0.26, center.dy)
      ..close();

    canvas.drawPath(innerDiamond, Paint()..color = innerAccent);

    // Tiny specular highlight gem at the top facet
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius * 0.08),
      radius * 0.055,
      Paint()..color = onDark ? AppColors.maroonDeep : AppColors.goldSoft,
    );
  }

  @override
  bool shouldRepaint(covariant _OrnivaEmblemPainter oldDelegate) {
    return oldDelegate.onDark != onDark;
  }
}
