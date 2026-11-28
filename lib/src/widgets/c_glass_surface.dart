import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Frosted glass container with automatic blur degradation.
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
      // Backdrop saturate (web backdrop-filter saturate) has no dart:ui
      // ImageFilter counterpart in the current SDK; blur-only is the
      // supported degradation and reads near-identical over neutral content.
      // Preserve the expanded CanvasKit filter bounds at rounded edges.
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
              filter: ImageFilter.blur(
                sigmaX: resolvedSigma,
                sigmaY: resolvedSigma,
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
        // Paint after the backdrop, with a full-size canvas for the shadow.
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
    // Clear the panel interior in an isolated layer to keep its shadow off the glass.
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
