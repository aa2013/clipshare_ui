import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';
import 'glass_backdrop.dart';

/// 单团径向渐变光晕。
/// A single radial-gradient glow.
class CMeshGlow {
  const CMeshGlow({
    required this.center,
    required this.color,
    this.radius = 0.8,
    this.falloff = 1,
  });

  final Alignment center;
  final Color color;
  final double radius;

  /// 不透明度衰减完成位置。
  /// Where the opacity fade completes.
  final double falloff;

  @override
  bool operator ==(Object other) =>
      other is CMeshGlow &&
      other.center == center &&
      other.color == color &&
      other.radius == radius &&
      other.falloff == falloff;

  @override
  int get hashCode => Object.hash(center, color, radius, falloff);
}

/// Mesh 舞台背景：底色加若干径向品牌光晕。
/// Mesh stage background: a base color plus radial brand glows.
class CMeshBackground extends StatelessWidget {
  const CMeshBackground({super.key, this.glows, this.base = true, this.child});

  final List<CMeshGlow>? glows;

  /// 是否绘制基础底色。
  /// Whether to paint the base color.
  final bool base;

  final Widget? child;

  static List<CMeshGlow> defaultGlows(AppColors colors) => [
    CMeshGlow(
      center: const Alignment(-0.84, -0.92),
      radius: 0.9,
      falloff: 0.72,
      color: colors.stageCyan,
    ),
    CMeshGlow(
      center: const Alignment(0.28, -0.52),
      radius: 0.85,
      falloff: 0.74,
      color: colors.stageViolet,
    ),
    CMeshGlow(
      center: const Alignment(0.92, 0.92),
      radius: 0.85,
      falloff: 0.72,
      color: colors.stageBlue,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final material = context.cMaterial;
    final gradientOn = material.resolveGradient(null);
    final blurEnabled = material.resolveBlur(null);
    return _MeshSurface(
      baseColor: base ? colors.stageBase : null,
      glows: gradientOn ? (glows ?? defaultGlows(colors)) : const [],
      // 材质开启模糊时同时烘焙预模糊背景，供玻璃卡片采样。
      // Bake the pre-blurred backdrop for glass cards when blur is enabled.
      blurSigma: blurEnabled ? material.glassSigma : null,
      blurSaturation: material.glassSaturation,
      child: child,
    );
  }
}

/// 光晕背景图层：把底色与光晕预烘焙为图片，绘制在子组件下方。
/// Glow background layer: bakes the base color and glows into an image behind the child.
class _MeshSurface extends StatefulWidget {
  const _MeshSurface({
    required this.baseColor,
    required this.glows,
    required this.blurSigma,
    required this.blurSaturation,
    this.child,
  });

  final Color? baseColor;
  final List<CMeshGlow> glows;

  /// 为空表示不烘焙预模糊背景。
  /// Null disables baking the pre-blurred backdrop.
  final double? blurSigma;

  /// 预模糊背景使用的饱和度，需与玻璃卡片保持一致。
  /// Saturation used by the pre-blurred backdrop, matching glass cards.
  final double blurSaturation;

  final Widget? child;

  @override
  State<_MeshSurface> createState() => _MeshSurfaceState();
}

class _MeshSurfaceState extends State<_MeshSurface> {
  ui.Image? _image;
  Size _bakedSize = Size.zero;
  double _bakedDpr = 0;
  Color? _bakedBaseColor;
  List<CMeshGlow> _bakedGlows = const [];

  ui.Image? _blurredImage;
  Size _blurredSize = Size.zero;
  double _blurredDpr = 0;
  double? _blurredSigma;
  double? _blurredSaturation;

  /// 烘焙 [_blurredImage] 时使用的源图；源图身份变化即需重新烘焙。
  /// Source image used for [_blurredImage]; a different source requires a rebake.
  ui.Image? _blurredSource;

  /// 背景图左上角对应的 render object，供玻璃卡片换算采样区域。
  /// Render object mapped to the image top-left, used for sampling.
  final GlobalKey _originKey = GlobalKey();

  @override
  void dispose() {
    _image?.dispose();
    _blurredImage?.dispose();
    super.dispose();
  }

  /// 返回目标画笔尺寸对应的背景图；尺寸、DPR、底色或光晕变化时重建。
  /// Returns the backdrop image for the paint size, rebuilding on any change.
  ui.Image? _ensureImage(Size size, double dpr) {
    if (!size.isFinite || size.isEmpty || dpr <= 0) {
      return null;
    }
    final unchanged = _image != null &&
        _bakedSize == size &&
        _bakedDpr == dpr &&
        _bakedBaseColor == widget.baseColor &&
        listEquals(_bakedGlows, widget.glows);
    if (unchanged) {
      return _image;
    }
    _image?.dispose();
    _image = _bakeImage(size, dpr);
    _bakedSize = size;
    _bakedDpr = dpr;
    _bakedBaseColor = widget.baseColor;
    _bakedGlows = List<CMeshGlow>.unmodifiable(widget.glows);
    return _image;
  }

  /// 按逻辑尺寸与 DPR 烘焙底色和光晕；绘制参数与直接绘制时保持一致。
  /// Bakes base color and glows at the logical size and DPR, matching direct painting.
  ui.Image? _bakeImage(Size size, double dpr) {
    final width = (size.width * dpr).ceil();
    final height = (size.height * dpr).ceil();
    if (width <= 0 || height <= 0) {
      return null;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(dpr);
    final rect = Offset.zero & size;
    final baseColor = widget.baseColor;
    if (baseColor != null) {
      canvas.drawRect(rect, Paint()..color = baseColor);
    }
    for (final glow in widget.glows) {
      final shader = RadialGradient(
        center: glow.center,
        radius: glow.radius,
        colors: [glow.color, glow.color.withValues(alpha: 0)],
        stops: [0.0, glow.falloff],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = shader);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    return image;
  }

  /// 返回预模糊背景图；底图、尺寸或模糊参数变化时重建。
  /// Returns the pre-blurred image, rebuilding when the source or settings change.
  ui.Image? _ensureBlurredImage(Size size, double dpr) {
    final sigma = widget.blurSigma;
    if (sigma == null || _image == null) {
      _blurredImage?.dispose();
      _blurredImage = null;
      _blurredSource = null;
      return null;
    }
    final unchanged = _blurredImage != null &&
        identical(_blurredSource, _image) &&
        _blurredSize == size &&
        _blurredDpr == dpr &&
        _blurredSigma == sigma &&
        _blurredSaturation == widget.blurSaturation;
    if (unchanged) {
      return _blurredImage;
    }
    _blurredImage?.dispose();
    _blurredImage = _bakeBlurredImage(
      _image!,
      sigma,
      widget.blurSaturation,
      dpr,
    );
    _blurredSource = _image;
    _blurredSize = size;
    _blurredDpr = dpr;
    _blurredSigma = sigma;
    _blurredSaturation = widget.blurSaturation;
    return _blurredImage;
  }

  /// 在设备像素下先饱和再模糊，与玻璃卡片的 compose 顺序一致。
  /// Applies saturation then blur in device pixels, matching the glass compose order.
  ui.Image? _bakeBlurredImage(
    ui.Image source,
    double sigma,
    double saturation,
    double dpr,
  ) {
    final width = source.width;
    final height = source.height;
    if (width <= 0 || height <= 0) {
      return null;
    }
    final rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final layerPaint = Paint()
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: sigma * dpr,
        sigmaY: sigma * dpr,
        tileMode: TileMode.clamp,
      );
    canvas.saveLayer(rect, layerPaint);
    final paint = Paint();
    if ((saturation - 1).abs() >= 0.01) {
      paint.colorFilter = ColorFilter.matrix(
        cGlassSaturationMatrix(saturation),
      );
    }
    canvas.drawImage(source, Offset.zero, paint);
    canvas.restore();
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    // 无光晕时底色用纯色绘制，避免为纯色分配整窗图片。
    // Without glows, paint the base color directly to avoid a full-window image.
    if (widget.glows.isEmpty) {
      final baseColor = widget.baseColor;
      if (baseColor == null) {
        return child ?? const SizedBox.shrink();
      }
      return ColoredBox(color: baseColor, child: child);
    }
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final image = _ensureImage(size, dpr);
        if (image == null) {
          return child ?? const SizedBox.shrink();
        }
        final blurred = _ensureBlurredImage(size, dpr);
        final stack = Stack(
          key: _originKey,
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: RawImage(
                image: image,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
            ?child,
          ],
        );
        final sigma = widget.blurSigma;
        if (blurred == null || sigma == null) {
          return stack;
        }
        // 背景图与坐标信息下发给子树，由 CGlassMeshBackdrop 决定是否启用。
        // Provide the image and mapping to the subtree; CGlassMeshBackdrop opts in.
        return CGlassBackdropData(
          image: blurred,
          dpr: dpr,
          sigma: sigma,
          saturation: widget.blurSaturation,
          originKey: _originKey,
          child: stack,
        );
      },
    );
  }
}
