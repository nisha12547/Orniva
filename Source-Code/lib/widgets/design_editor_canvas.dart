import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/design_component.dart';

/// Touch-interactive velvet editor canvas supporting drag repositioning,
/// tap selection, custom-painted component geometry, and alignment guides.
class DesignEditorCanvas extends StatelessWidget {
  const DesignEditorCanvas({
    super.key,
    required this.components,
    required this.selectedId,
    required this.onSelect,
    required this.onDragStart,
    required this.onDragUpdate,
  });

  final List<DesignComponent> components;
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<String> onDragStart;
  final void Function(String id, double dx, double dy) onDragUpdate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(null),
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 1.05,
                  colors: [
                    Color(0xFF4B1420),
                    Color(0xFF280B12),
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
                  // Subtle alignment guide & collar arc silhouette
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _EditorBackdropPainter()),
                    ),
                  ),

                  // Draggable interactive jewellery components
                  for (final component in components)
                    _InteractiveComponentNode(
                      component: component,
                      canvasWidth: width,
                      canvasHeight: height,
                      selected: component.id == selectedId,
                      onTap: () => onSelect(component.id),
                      onPanStart: () => onDragStart(component.id),
                      onPanUpdate: (delta) {
                        onDragUpdate(
                          component.id,
                          delta.dx / math.max(width, 1),
                          delta.dy / math.max(height, 1),
                        );
                      },
                    ),

                  if (components.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          'Canvas is empty.\nTap any component below to add it.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.goldSoft.withValues(alpha: 0.78),
                              ),
                        ),
                      ),
                    ),

                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.36),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.goldLight.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          '${components.length} ${components.length == 1 ? 'layer' : 'layers'} • Drag to move',
                          style: const TextStyle(
                            color: AppColors.goldSoft,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InteractiveComponentNode extends StatelessWidget {
  const _InteractiveComponentNode({
    required this.component,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.selected,
    required this.onTap,
    required this.onPanStart,
    required this.onPanUpdate,
  });

  final DesignComponent component;
  final double canvasWidth;
  final double canvasHeight;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPanStart;
  final ValueChanged<Offset> onPanUpdate;

  @override
  Widget build(BuildContext context) {
    final size = 56.0 * component.scale;
    final left = component.x * canvasWidth - size / 2;
    final top = component.y * canvasHeight - size / 2;

    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: Semantics(
        button: true,
        selected: selected,
        label: component.label,
        child: GestureDetector(
          key: ValueKey('editor-comp-${component.id}'),
          onTap: onTap,
          onPanStart: (_) => onPanStart(),
          onPanUpdate: (details) => onPanUpdate(details.delta),
          child: Container(
            decoration: selected
                ? BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.goldLight,
                      width: 1.8,
                    ),
                    color: AppColors.goldLight.withValues(alpha: 0.08),
                  )
                : null,
            child: CustomPaint(
              painter: _ComponentShapePainter(component: component),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorBackdropPainter extends CustomPainter {
  const _EditorBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    // Subtle center guides
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      gridPaint,
    );

    // Subtle guiding neckline arc
    final arcPaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final arc = Path()
      ..moveTo(size.width * 0.18, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.72,
        size.width * 0.82,
        size.height * 0.28,
      );
    canvas.drawPath(arc, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ComponentShapePainter extends CustomPainter {
  const _ComponentShapePainter({required this.component});

  final DesignComponent component;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.36;

    final metalStroke = Paint()
      ..color = component.secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, r * 0.22);
    final fill = Paint()..color = component.color;
    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.48);

    switch (component.shape) {
      case 'Diamond':
        final path = Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.9, c.dy)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r * 0.9, c.dy)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, metalStroke);
      case 'Teardrop':
        final drop = Path()
          ..moveTo(c.dx, c.dy - r * 1.05)
          ..quadraticBezierTo(c.dx + r * 0.95, c.dy + r * 0.4, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx - r * 0.95, c.dy + r * 0.4, c.dx, c.dy - r * 1.05)
          ..close();
        canvas.drawPath(drop, fill);
        canvas.drawPath(drop, metalStroke);
      case 'Lotus':
        for (final angle in [-0.6, 0.0, 0.6]) {
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(0, -r * 0.15), width: r * 0.72, height: r * 1.5),
            Paint()..color = component.secondaryColor,
          );
          canvas.restore();
        }
        canvas.drawCircle(c, r * 0.52, fill);
      case 'Crescent':
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 0.85),
          0.2,
          math.pi - 0.4,
          false,
          Paint()
            ..color = component.secondaryColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.42
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(c.dx, c.dy + r * 0.08), r * 0.34, fill);
      case 'Coin':
        canvas.drawCircle(c, r, Paint()..color = component.secondaryColor);
        canvas.drawCircle(c, r * 0.66, fill);
        canvas.drawCircle(
          c,
          r * 0.84,
          Paint()
            ..color = Colors.black26
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      default: // Round
        canvas.drawCircle(c, r, fill);
        canvas.drawCircle(c, r, metalStroke);
    }

    canvas.drawCircle(Offset(c.dx - r * 0.28, c.dy - r * 0.28), r * 0.16, highlight);
  }

  @override
  bool shouldRepaint(covariant _ComponentShapePainter oldDelegate) {
    return oldDelegate.component.color != component.color ||
        oldDelegate.component.secondaryColor != component.secondaryColor ||
        oldDelegate.component.shape != component.shape ||
        oldDelegate.component.scale != component.scale;
  }
}
