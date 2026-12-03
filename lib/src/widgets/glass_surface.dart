import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// 玻璃背景滤镜，先套 CSS saturate() 同源矩阵再模糊。
/// Glass backdrop filter; applies a CSS saturate() matrix then blurs.
ImageFilter _glassBackdropFilter(double sigma, double saturation) {
  final blur = ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
  if ((saturation - 1).abs() < 0.01) {
    return blur;
  }
  final s = saturation;
  return ImageFilter.compose(
    outer: blur,
    inner: ColorFilter.matrix(<double>[
      0.213 + 0.787 * s,
      0.715 - 0.715 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 + 0.285 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 - 0.715 * s,
      0.072 + 0.928 * s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  );
}

/// 毛玻璃容器。
/// Frosted glass container.
class CGlassSurface extends StatelessWidget {
  const CGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.sigma,
    this.small = false,
    this.color,
    this.gradient,
    this.boxShadow,
    this.padding,
    this.useBlur,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double? sigma;
  final bool small;
  final Color? color;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;
  final EdgeInsetsGeometry? padding;
  final bool? useBlur;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final material = context.cMaterial;

    final blurEnabled = material.resolveBlur(useBlur);
    final resolvedRadius = borderRadius ?? radii.borderLg;
    final resolvedSigma =
        sigma ?? (small ? material.glassSigmaSm : material.glassSigma);
    final resolvedColor = gradient == null
        ? (color ?? colors.resolveGlassBg(blurEnabled))
        : null;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: resolvedColor,
        gradient: gradient,
        borderRadius: resolvedRadius,
      ),
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    if (blurEnabled && resolvedSigma > 0) {
      final margin = (resolvedSigma * 3).clamp(24.0, 96.0);
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -margin,
            top: -margin,
            right: -margin,
            bottom: -margin,
            child: BackdropFilter(
              filter: _glassBackdropFilter(
                resolvedSigma,
                material.glassSaturation,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          content,
        ],
      );
    }

    final clipped = ClipRRect(
      borderRadius: resolvedRadius,
      clipBehavior: clipBehavior,
      child: content,
    );

    if (boxShadow == null || boxShadow!.isEmpty) {
      return clipped;
    }

    final shadowExtent = boxShadow!.fold<double>(1, (current, shadow) {
      final offset = math.max(shadow.offset.dx.abs(), shadow.offset.dy.abs());
      return math.max(
        current,
        offset + shadow.blurSigma * 3 + shadow.spreadRadius.abs() + 1,
      );
    });
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        clipped,
        Positioned(
          left: -shadowExtent,
          top: -shadowExtent,
          right: -shadowExtent,
          bottom: -shadowExtent,
          child: IgnorePointer(
            child: CustomPaint(
              painter: _CGlassShadowPainter(
                borderRadius: resolvedRadius,
                shadows: boxShadow!,
                inset: shadowExtent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CGlassShadowPainter extends CustomPainter {
  const _CGlassShadowPainter({
    required this.borderRadius,
    required this.shadows,
    required this.inset,
  });

  final BorderRadius borderRadius;
  final List<BoxShadow> shadows;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final panelBounds = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    if (panelBounds.isEmpty) return;

    final panel = borderRadius.toRRect(panelBounds);
    canvas.saveLayer(Offset.zero & size, Paint());
    for (final shadow in shadows) {
      final shadowPanel = panel
          .inflate(shadow.spreadRadius)
          .shift(shadow.offset);
      canvas.drawRRect(shadowPanel, shadow.toPaint());
    }
    canvas.drawRRect(panel, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CGlassShadowPainter oldDelegate) {
    if (oldDelegate.borderRadius != borderRadius ||
        oldDelegate.inset != inset ||
        oldDelegate.shadows.length != shadows.length) {
      return true;
    }
    for (var i = 0; i < shadows.length; i++) {
      if (oldDelegate.shadows[i] != shadows[i]) return true;
    }
    return false;
  }
}
