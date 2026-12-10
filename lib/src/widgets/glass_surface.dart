import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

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
class _CGlassStaticBackdrop extends StatelessWidget {
  const _CGlassStaticBackdrop({required this.scope});

  final CGlassBackdropScope scope;

  @override
  Widget build(BuildContext context) {
    // 采样区域取决于绘制时的全局位置；滚动只平移合成图层、不会重绘，
    // 需要订阅滚动位置，让玻璃面在相对背景移动时重新采样。
    // The sampled region depends on the paint-time global position; scrolling
    // only translates composited layers, so the surface must resample on scroll.
    return _CGlassStaticBackdropBox(
      scope: scope,
      scrollPosition: Scrollable.maybeOf(context)?.position,
    );
  }
}

class _CGlassStaticBackdropBox extends LeafRenderObjectWidget {
  const _CGlassStaticBackdropBox({
    required this.scope,
    required this.scrollPosition,
  });

  final CGlassBackdropScope scope;
  final ScrollPosition? scrollPosition;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderCGlassStaticBackdrop(scope, scrollPosition);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCGlassStaticBackdrop renderObject,
  ) {
    renderObject
      ..scope = scope
      ..scrollPosition = scrollPosition;
  }
}

/// 按全局坐标截取背景图的对应区域绘制。
/// Draws the matching image region based on global coordinates.
///
/// 采样区域与全局位置绑定，而图层平移（滚动、布局位移、祖先变换）不会触发重绘，
/// 采样区会停留在旧位置。因此需要监听滚动位置，并在每帧结束后比对绘制时的
/// 全局位置作为兜底，位置变化即重绘。
/// The sampled region is tied to the global position, but layer translation
/// (scrolling, layout shifts, ancestor transforms) does not repaint; without
/// correction the surface keeps sampling the stale region. Listen to the scroll
/// position and, as a fallback, compare the global position after each frame.
class _RenderCGlassStaticBackdrop extends RenderBox {
  _RenderCGlassStaticBackdrop(this._scope, ScrollPosition? scrollPosition)
    : _scrollPosition = scrollPosition {
    _scrollPosition?.addListener(_handlePositionChanged);
  }

  CGlassBackdropScope _scope;

  ScrollPosition? _scrollPosition;

  /// 上一次绘制时使用的全局位置，为空表示尚未绘制过。
  /// Global position used by the last paint; null before the first paint.
  Offset? _paintedGlobalOffset;

  bool _positionCheckScheduled = false;

  set scope(CGlassBackdropScope value) {
    if (identical(value, _scope)) {
      return;
    }
    _scope = value;
    markNeedsPaint();
  }

  set scrollPosition(ScrollPosition? value) {
    if (identical(value, _scrollPosition)) {
      return;
    }
    _scrollPosition?.removeListener(_handlePositionChanged);
    _scrollPosition = value;
    _scrollPosition?.addListener(_handlePositionChanged);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _schedulePositionCheck();
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_handlePositionChanged);
    super.dispose();
  }

  void _handlePositionChanged() {
    markNeedsPaint();
  }

  /// 每帧结束后比对当前全局位置与绘制时的位置，发现移动就重绘。
  /// Compares the global position with the painted one after each frame.
  void _schedulePositionCheck() {
    if (_positionCheckScheduled || !attached) {
      return;
    }
    _positionCheckScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback(_checkPositionAfterFrame);
  }

  void _checkPositionAfterFrame(Duration _) {
    _positionCheckScheduled = false;
    if (!attached) {
      return;
    }
    final painted = _paintedGlobalOffset;
    if (painted != null && localToGlobal(Offset.zero) != painted) {
      markNeedsPaint();
    }
    _schedulePositionCheck();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final image = _scope.image;
    // Image.debugDisposed 仅在开启断言时可用，release 下读取会直接抛异常；
    // 该判断只用于开发期拦截已释放的烘焙图，发布构建必须跳过。
    // Image.debugDisposed is only available when asserts are enabled and throws
    // in release; this is a debug-only guard for a disposed baked image.
    var disposed = false;
    assert(() {
      disposed = image.debugDisposed;
      return true;
    }());
    if (disposed || size.isEmpty) {
      _paintedGlobalOffset = null;
      return;
    }
    final originContext = _scope.originKey.currentContext;
    final originObject = originContext?.findRenderObject();
    if (originObject is! RenderBox || !originObject.attached) {
      _paintedGlobalOffset = null;
      return;
    }
    final global = localToGlobal(Offset.zero);
    _paintedGlobalOffset = global;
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
