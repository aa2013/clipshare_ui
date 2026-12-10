import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

/// 紧凑的确定型环形进度。
/// Compact determinate ring progress.
class CRingProgress extends StatelessWidget {
  const CRingProgress({
    super.key,
    required this.value,
    this.size = 14,
    this.strokeWidth = 2,
    this.trackColor,
    this.color,
    this.animate = true,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color? trackColor;
  final Color? color;

  /// 是否对取值做补间；逐帧驱动（倒计时环）须关掉，否则环始终落后一帧。
  /// Whether value changes are tweened; per-frame drivers (countdown) turn it off.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final clamped = value.clamp(0.0, 100.0);

    if (!animate) {
      return _paint(clamped, colors);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: context.cMotion.trans,
      curve: context.cMotion.ease,
      builder: (context, animatedValue, _) => _paint(animatedValue, colors),
    );
  }

  Widget _paint(double percent, AppColors colors) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(
        progress: percent / 100,
        strokeWidth: strokeWidth,
        trackColor: trackColor ?? colors.ink.withValues(alpha: 0.16),
        arcColor: color ?? colors.brandFill,
      ),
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
