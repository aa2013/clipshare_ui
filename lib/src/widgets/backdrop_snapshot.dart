import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// 背景快照捕获结果：低分辨率图像及其捕获像素比。
///
/// 捕获图像尺寸按 `ceil` 取整，可能比内容实际占用的像素多出不足一个像素的边；
/// 绘制时须按 [pixelRatio] 取真实源区域，避免把补边一起拉满导致画面偏移。
/// Capture result of a backdrop snapshot: the low-resolution image and the pixel
/// ratio it was captured with.
///
/// The image size is rounded up with `ceil`, so it may include less than one
/// pixel of padding beyond the painted content. Callers must map the exact
/// source area using [pixelRatio] instead of stretching the padded image, which
/// would shift the scene.
class CBackdropSnapshotData {
  const CBackdropSnapshotData({
    required this.image,
    required this.pixelRatio,
  });

  /// 已捕获（或已烘焙模糊）的低分辨率图像，由调用方负责释放。
  /// Captured (or blur-baked) low-resolution image; owned and disposed by the caller.
  final ui.Image image;

  /// 捕获时每个逻辑像素对应的图像像素数。
  /// Number of image pixels captured per logical pixel.
  final double pixelRatio;

  /// 释放持有图像。
  /// Disposes the owned image.
  void dispose() {
    image.dispose();
  }
}

/// 背景快照边界：包裹窗口根内容，供浮层打开时冻结当前画面。
///
/// 遮罩改用冻结画面做静态模糊后，不再需要实时 `BackdropFilter` 读回整窗背景，
/// 省掉每层整窗尺寸的离屏纹理。边界应包在窗口导航器之上、标题栏之外的根内容外层，
/// 这样捕获到的画面就是遮罩下方的完整背景。
/// Backdrop snapshot boundary wrapping the window root content.
///
/// Overlays can freeze the current frame instead of reading the live backdrop,
/// which avoids one window-sized offscreen texture per live blur. The boundary
/// should wrap the content root above the window navigator.
class CBackdropSnapshotBoundary extends StatefulWidget {
  const CBackdropSnapshotBoundary({super.key, required this.child});

  /// 窗口根内容。
  /// Window root content.
  final Widget child;

  /// 捕获当前窗口背景为低分辨率图像。
  ///
  /// 以离 [context] 最近的根 `Overlay` 为目标区域，因此浮层遮罩与捕获画面
  /// 处在同一坐标空间（标题栏等 Overlay 之外的内容不会被带入）。
  /// [scale] 是相对逻辑尺寸的采样比例，越小越省内存，配合放大铺满使用。
  /// 返回结果由调用方负责释放；无边界、尚未绘制或引擎不支持时返回 null。
  /// Captures the current window backdrop at a reduced resolution.
  ///
  /// The target area is the root `Overlay` enclosing [context], so the scrim and
  /// the captured frame share the same coordinate space (content outside the
  /// overlay, such as the title bar, is not included). [scale] is the sample
  /// ratio relative to the logical size. The caller owns and disposes the result.
  /// Returns null when there is no boundary, nothing is painted yet, or the
  /// engine cannot capture.
  static CBackdropSnapshotData? capture(BuildContext context, {double scale = 0.25}) {
    final scope = context.getInheritedWidgetOfExactType<_CBackdropSnapshotScope>();
    return scope?.state._capture(context, scale);
  }

  /// 捕获当前背景并把模糊一次性烘焙进小图，供 `CBackdropSnapshot` 直接绘制。
  ///
  /// 运行时不再做任何滤镜，避免整窗尺寸的离屏纹理；[sigma] 是放大到全屏后
  /// 期望的逻辑模糊半径。返回结果由调用方负责释放；捕获或烘焙失败时返回 null。
  /// Captures the backdrop and bakes the blur into the small image once so
  /// `CBackdropSnapshot` can draw it without a runtime filter.
  ///
  /// [sigma] is the logical blur radius expected after scaling up to the full
  /// window. The caller owns and disposes the result. Returns null when capture
  /// or baking fails.
  static CBackdropSnapshotData? captureBlurred(
    BuildContext context, {
    required double sigma,
    double scale = 0.25,
  }) {
    final snapshot = capture(context, scale: scale);
    if (snapshot == null) {
      return null;
    }
    final blurred = _bakeBlur(snapshot.image, sigma * scale);
    snapshot.dispose();
    if (blurred == null) {
      return null;
    }
    return CBackdropSnapshotData(
      image: blurred,
      pixelRatio: snapshot.pixelRatio,
    );
  }

  /// 把 [image] 的模糊结果同步烘焙成同尺寸新图。
  /// Bakes a blurred copy of [image] synchronously at the same size.
  static ui.Image? _bakeBlur(ui.Image image, double sigma) {
    if (sigma <= 0) {
      return null;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final bounds = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    // drawImage 不应用 Paint.imageFilter，须用带滤镜的 saveLayer 包住绘制。
    // Paint.imageFilter is not applied by drawImage; wrap the draw in a filtered saveLayer.
    final paint = Paint()
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: sigma,
        sigmaY: sigma,
      );
    canvas.saveLayer(bounds, paint);
    canvas.drawImage(image, Offset.zero, Paint()..filterQuality = FilterQuality.medium);
    canvas.restore();
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(image.width, image.height);
    } on Object {
      return null;
    } finally {
      picture.dispose();
    }
  }

  @override
  State<CBackdropSnapshotBoundary> createState() => _CBackdropSnapshotBoundaryState();
}

class _CBackdropSnapshotBoundaryState extends State<CBackdropSnapshotBoundary> {
  final _boundaryKey = GlobalKey();

  /// 把根重绘边界渲染成低分辨率快照；尚未绘制或失败时返回 null。
  /// Renders the root repaint boundary into a low-resolution snapshot.
  CBackdropSnapshotData? _capture(BuildContext context, double scale) {
    final boundary = _boundaryKey.currentContext?.findRenderObject() as _CBackdropSnapshotRenderObject?;
    if (boundary == null || !boundary.attached) {
      return null;
    }
    final dpr = View.of(context).devicePixelRatio;
    final pixelRatio = scale * dpr;
    final image = boundary.capture(_resolveBounds(context, boundary), pixelRatio);
    if (image == null) {
      return null;
    }
    return CBackdropSnapshotData(
      image: image,
      pixelRatio: pixelRatio,
    );
  }

  /// 计算快照区域：有根 Overlay 时取其矩形，否则取整个边界。
  /// Resolves the capture area: the root Overlay rect when available, else the boundary.
  Rect _resolveBounds(BuildContext context, RenderObject boundary) {
    final overlay = context.findRootAncestorStateOfType<OverlayState>();
    final overlayBox = overlay?.context.findRenderObject();
    if (overlayBox is RenderBox && overlayBox.attached && overlayBox.hasSize && boundary is RenderBox) {
      final origin = overlayBox.localToGlobal(Offset.zero, ancestor: boundary);
      return origin & overlayBox.size;
    }
    return Offset.zero & (boundary as RenderBox).size;
  }

  @override
  Widget build(BuildContext context) {
    return _CBackdropSnapshotScope(
      state: this,
      child: _CBackdropSnapshotView(
        key: _boundaryKey,
        child: widget.child,
      ),
    );
  }
}

/// 可同步截取重绘边界的渲染对象。
///
/// 直接读取上一层已绘制内容，不要求当前帧没有待重绘任务；浮层在点击回调里
/// 打开时控件本身常已标记重绘，此时仍应冻结点击前的画面。
/// Render object that captures its repaint boundary synchronously.
///
/// It reads the last painted layer instead of requiring a clean frame, since a
/// control tapped to open an overlay usually marks itself dirty in the same
/// callback and the backdrop before the tap is still the desired snapshot.
class _CBackdropSnapshotRenderObject extends RenderRepaintBoundary {
  /// 按 [pixelRatio] 截取 [bounds] 区域；无图层或失败时返回 null。
  /// Captures the [bounds] area at [pixelRatio], or null on failure.
  ui.Image? capture(Rect bounds, double pixelRatio) {
    final offsetLayer = layer;
    if (offsetLayer is! OffsetLayer) {
      return null;
    }
    try {
      return offsetLayer.toImageSync(bounds, pixelRatio: pixelRatio);
    } on Object {
      return null;
    }
  }
}

/// 承载快照渲染对象的单子节点。
/// Single-child host for the snapshot render object.
class _CBackdropSnapshotView extends SingleChildRenderObjectWidget {
  const _CBackdropSnapshotView({super.key, required Widget child}) : super(child: child);

  @override
  _CBackdropSnapshotRenderObject createRenderObject(BuildContext context) {
    return _CBackdropSnapshotRenderObject();
  }
}

/// 向子树暴露背景快照捕获入口。
/// Exposes the backdrop snapshot capture entry to descendants.
class _CBackdropSnapshotScope extends InheritedWidget {
  const _CBackdropSnapshotScope({required this.state, required super.child});

  final _CBackdropSnapshotBoundaryState state;

  @override
  bool updateShouldNotify(_CBackdropSnapshotScope oldWidget) {
    return state != oldWidget.state;
  }
}

/// 静态背景快照层。
///
/// 绘制已经烘焙好模糊的低分辨率背景图并铺满父级；运行时没有滤镜，
/// 不会为遮罩分配整窗尺寸的离屏纹理。[opacity] 通过绘制参数直接调制图像
/// 透明度，避免 `Opacity` 层把整窗画面先渲染到离屏纹理。
///
/// 图像尺寸因 `ceil` 取整可能比内容实际像素多出不足一个像素的边，
/// 绘制时按 [pixelRatio] 取真实源区域映射到整个逻辑矩形，不把补边一起拉满，
/// 否则内容会被多压缩约一个低分辨率像素而出现肉眼可见的偏移。
/// Static backdrop snapshot layer.
///
/// Draws a pre-blurred, low-resolution backdrop image stretched to fill the
/// parent. No runtime filter runs, so the scrim allocates no window-sized
/// offscreen textures. [opacity] modulates the image alpha through the paint
/// instead of an `Opacity` layer that would rasterize the whole frame offscreen.
///
/// The image size is rounded up with `ceil`, so it may carry less than one
/// pixel of padding. Painting maps the exact content source area using
/// [pixelRatio] onto the logical rect instead of stretching the padded image,
/// which would compress the scene by one low-resolution pixel and shift it.
class CBackdropSnapshot extends StatelessWidget {
  const CBackdropSnapshot({
    super.key,
    required this.image,
    this.pixelRatio = 1,
    this.opacity = 1,
  });

  /// 已烘焙模糊的背景图，由调用方负责释放。
  /// Pre-blurred backdrop image; owned and disposed by the caller.
  final ui.Image image;

  /// 捕获该图像时每个逻辑像素对应的图像像素数。
  /// Image pixels per logical pixel used when capturing this image.
  final double pixelRatio;

  /// 绘制不透明度，取值 0~1；小于等于 0 时不绘制图像。
  /// Draw opacity in 0~1; the image is skipped when it is not positive.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final alpha = opacity.clamp(0.0, 1.0);
    // 背景快照只负责绘制，不参与命中测试：盖在弹窗路由上层时不能挡住点击。
    // Draw-only layer: must not swallow taps meant for the barrier beneath it.
    return IgnorePointer(
      child: ClipRect(
        // 约束宽松时也铺满父级，避免退化成零尺寸。
        // Fill the parent even with loose constraints instead of collapsing.
        child: CustomPaint(
          size: Size.infinite,
          painter: _BackdropSnapshotPainter(
            image: image,
            pixelRatio: pixelRatio,
            opacity: alpha,
          ),
        ),
      ),
    );
  }
}

/// 把背景快照按真实源区域铺满绘制区域的画笔。
/// Painter that maps the real source area of a backdrop snapshot to fill the paint bounds.
class _BackdropSnapshotPainter extends CustomPainter {
  const _BackdropSnapshotPainter({
    required this.image,
    required this.pixelRatio,
    required this.opacity,
  });

  final ui.Image image;
  final double pixelRatio;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || size.isEmpty) {
      return;
    }
    final imageWidth = image.width.toDouble();
    final imageHeight = image.height.toDouble();
    // 只取内容实际覆盖的像素区域，ceil 补齐的尾边不参与映射。
    // Take only the pixels actually covered by content; the ceil padding is excluded.
    final sourceWidth = math.min(imageWidth, size.width * pixelRatio);
    final sourceHeight = math.min(imageHeight, size.height * pixelRatio);
    if (sourceWidth <= 0 || sourceHeight <= 0) {
      return;
    }
    final source = Rect.fromLTWH(0, 0, sourceWidth, sourceHeight);
    final destination = Offset.zero & size;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      // 白色按 alpha 调制，逐像素乘算图像通道与透明度，不引入额外图层。
      // White modulates by alpha without introducing an extra layer.
      ..colorFilter = ColorFilter.mode(
        Color.fromRGBO(255, 255, 255, opacity),
        BlendMode.modulate,
      );
    canvas.drawImageRect(image, source, destination, paint);
  }

  @override
  bool shouldRepaint(covariant _BackdropSnapshotPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.pixelRatio != pixelRatio ||
        oldDelegate.opacity != opacity;
  }
}
