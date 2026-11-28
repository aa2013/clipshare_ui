import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Compact determinate circular ring progress indicator.
class CRingProgress extends StatelessWidget {
  const CRingProgress({
    super.key,
    required this.value,
    this.size = 14,
    this.strokeWidth = 2,
    this.trackColor,
    this.color,
  });

  /// Progress from 0 to 100.
  final double value;
  final double size;
  final double strokeWidth;
  final Color? trackColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final motion = context.cMotion;
    final clamped = value.clamp(0.0, 100.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: motion.trans,
      curve: motion.ease,
      builder: (context, animatedValue, _) {
        return CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            progress: animatedValue / 100,
            strokeWidth: strokeWidth,
            trackColor: trackColor ?? colors.ink.withValues(alpha: 0.16),
            arcColor: color ?? colors.brandFill,
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.arcColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.arcColor != arcColor;
  }
}
