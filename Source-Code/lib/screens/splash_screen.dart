import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../widgets/orniva_logo.dart';

/// Branded jewellery-inspired splash screen with staggered entrance animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2200),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _dividerWidth;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  Timer? _transitionTimer;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );
    _dividerWidth = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.48, 1.0, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.48, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
    _transitionTimer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (_hasCompleted || !mounted) return;
    _hasCompleted = true;
    _transitionTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _transitionTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.18),
              radius: 1.15,
              colors: [
                AppColors.maroon,
                AppColors.maroonDeep,
                Color(0xFF23080D),
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const IgnorePointer(
                child: CustomPaint(
                  painter: _FiligreeBackgroundPainter(),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.xxxl,
                  ),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          return Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: const OrnivaLogo(size: 126, onDark: true),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          return Opacity(
                            opacity: _textOpacity.value,
                            child: SlideTransition(
                              position: _textSlide,
                              child: Column(
                                children: [
                                  Text(
                                    AppConstants.appName,
                                    style: textTheme.displaySmall?.copyWith(
                                      color: AppColors.creamBackground,
                                      letterSpacing: 7.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  SizedBox(
                                    width: 150 * _dividerWidth.value,
                                    child: Row(
                                      children: [
                                        const Expanded(
                                          child: Divider(
                                            color: AppColors.goldLight,
                                            thickness: 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.sm,
                                          ),
                                          child: Transform.rotate(
                                            angle: math.pi / 4,
                                            child: Container(
                                              width: 6,
                                              height: 6,
                                              color: AppColors.goldLight,
                                            ),
                                          ),
                                        ),
                                        const Expanded(
                                          child: Divider(
                                            color: AppColors.goldLight,
                                            thickness: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    AppConstants.appTagline,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.goldSoft.withValues(alpha: 0.9),
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const Spacer(flex: 3),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          return Opacity(
                            opacity: _textOpacity.value,
                            child: Column(
                              children: [
                                const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'HERITAGE CRAFTED OFFLINE',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.goldLight.withValues(alpha: 0.72),
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FiligreeBackgroundPainter extends CustomPainter {
  const _FiligreeBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final base = math.min(size.width, size.height);
    final strokePaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(center, base * 0.34, strokePaint);
    canvas.drawCircle(center, base * 0.46, strokePaint);
    canvas.drawCircle(center, base * 0.58, strokePaint);

    // Subtle radiating petal diamond frame
    for (var i = 0; i < 12; i++) {
      final angle = (i * math.pi) / 6;
      final start = Offset(
        center.dx + math.cos(angle) * base * 0.34,
        center.dy + math.sin(angle) * base * 0.34,
      );
      final end = Offset(
        center.dx + math.cos(angle) * base * 0.58,
        center.dy + math.sin(angle) * base * 0.58,
      );
      canvas.drawLine(start, end, strokePaint);
    }

    // Corner sparkle dots
    final dotPaint = Paint()..color = AppColors.goldLight.withValues(alpha: 0.14);
    for (final offset in [
      Offset(size.width * 0.16, size.height * 0.18),
      Offset(size.width * 0.84, size.height * 0.22),
      Offset(size.width * 0.18, size.height * 0.78),
      Offset(size.width * 0.82, size.height * 0.74),
    ]) {
      canvas.drawCircle(offset, 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
