import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'glass_backdrop.dart';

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
      final staticBackdrop = CGlassBackdropScope.maybeOf(context);
      final useStaticBackdrop = staticBackdrop != null &&
          (staticBackdrop.sigma - resolvedSigma).abs() < 0.01 &&
          (staticBackdrop.saturation - material.glassSaturation).abs() < 0.01;
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -margin,
            top: -margin,
            right: -margin,
            bottom: -margin,
            // 在预模糊范围内时直接采样背景图，否则实时抓取背景做模糊。
            // Sample the pre-blurred image when enabled, otherwise blur live.
            child: useStaticBackdrop
                ? _CGlassStaticBackdrop(scope: staticBackdrop)
                : BackdropFilter(
                    filter: cGlassBackdropFilter(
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

/// 从预模糊背景图采样当前区域并绘制。
/// Samples the pre-blurred backdrop image for the current area.
class _CGlassStaticBackdrop extends LeafRenderObjectWidget {
  const _CGlassStaticBackdrop({required this.scope});

  final CGlassBackdropScope scope;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderCGlassStaticBackdrop(scope);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCGlassStaticBackdrop renderObject,
  ) {
    renderObject.scope = scope;
  }
}

/// 按全局坐标截取背景图的对应区域绘制。
/// Draws the matching image region based on global coordinates.
class _RenderCGlassStaticBackdrop extends RenderBox {
  _RenderCGlassStaticBackdrop(this._scope);

  CGlassBackdropScope _scope;

  set scope(CGlassBackdropScope value) {
    if (identical(value, _scope)) {
      return;
    }
    _scope = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final image = _scope.image;
    if (image.debugDisposed || size.isEmpty) {
      return;
    }
    final originContext = _scope.originKey.currentContext;
    final originObject = originContext?.findRenderObject();
    if (originObject is! RenderBox || !originObject.attached) {
      return;
    }
    final global = localToGlobal(Offset.zero);
    final origin = originObject.localToGlobal(Offset.zero);
    final dpr = _scope.dpr;
    final source = Rect.fromLTWH(
      (global.dx - origin.dx) * dpr,
      (global.dy - origin.dy) * dpr,
      size.width * dpr,
      size.height * dpr,
    );
    final paint = Paint()..filterQuality = FilterQuality.none;
    context.canvas.drawImageRect(image, source, offset & size, paint);
  }
}
