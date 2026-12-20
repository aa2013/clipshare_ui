import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';
import 'glass_backdrop.dart';
import 'frame_drain.dart';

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
  /// 烘焙缩放：背景图按设备像素的该比例烘焙。光晕与预模糊结果足够平滑，
  /// 低分辨率不影响观感，整窗位图及其显存占用随之降到约 1/16。
  /// Bake scale: backdrop images are baked at this fraction of device pixels.
  /// Glows and the pre-blurred result are smooth enough that the lower
  /// resolution is not visible, while the window-sized bitmaps and their GPU
  /// memory drop to about 1/16.
  static const double _bakeScale = 0.25;

  /// 舞台尺寸停止变化后推迟排水的时长，拖拽缩放窗口期间不重复排水。
  /// Delay before the drain once the stage size stops changing, so a window
  /// being dragged does not drain on every step.
  static const Duration _drainDelay = Duration(milliseconds: 300);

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

  /// 上一次布局的舞台尺寸与 DPR，零值表示尚未布局。
  /// Last laid-out stage size and DPR; zero values mean not laid out yet.
  Size _stageSize = Size.zero;
  double _stageDpr = 0;

  Timer? _drainTimer;

  /// 空闲检查是否已登记到帧末。
  /// Whether an idle check is already registered for the end of a frame.
  var _idleCheckScheduled = false;

  @override
  void dispose() {
    _drainTimer?.cancel();
    _image?.dispose();
    _blurredImage?.dispose();
    super.dispose();
  }

  /// 记录舞台尺寸与 DPR；每次变化都重置排水定时器，连续变化只在其停下来后排一次。
  /// Records the stage size and DPR; every change restarts the drain timer,
  /// so a continuous change only drains once it stops.
  void _trackStage(Size size, double dpr) {
    if (size == _stageSize && dpr == _stageDpr) {
      return;
    }
    _stageSize = size;
    _stageDpr = dpr;
    _drainTimer?.cancel();
    _drainTimer = Timer(_drainDelay, () {
      _drainTimer = null;
      _drainWhenIdle();
    });
  }

  /// 等帧活动停下再排水：首屏加载、进场动画等还在出帧时，整页离屏纹理会被随后的帧继续占用。
  /// 每帧结束时若还有后续帧就继续等，等到第一个没有后续帧的帧。
  /// Waits for frame activity to stop before draining: while startup loading or
  /// entrance animations keep producing frames, later frames keep using the
  /// window-sized offscreen textures. Defers after any frame that has another
  /// frame queued and drains after the first one that does not.
  void _drainWhenIdle() {
    if (_idleCheckScheduled || !mounted) {
      return;
    }
    _idleCheckScheduled = true;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      _idleCheckScheduled = false;
      if (!mounted) {
        return;
      }
      if (binding.hasScheduledFrame) {
        _drainWhenIdle();
        return;
      }
      drainFrames();
    });
    binding.scheduleFrame();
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

  /// 按逻辑尺寸、DPR 与烘焙缩放烘焙底色和光晕；绘制参数与直接绘制时保持一致。
  /// Bakes base color and glows at the logical size scaled by the DPR and bake
  /// scale, matching direct painting.
  ui.Image? _bakeImage(Size size, double dpr) {
    final scale = dpr * _bakeScale;
    final width = (size.width * scale).ceil();
    final height = (size.height * scale).ceil();
    if (width <= 0 || height <= 0) {
      return null;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale);
    final rect = Offset.zero & size;
    // 图片尺寸向上取整后比舞台多出不足一个图片像素的边缘，底色与光晕必须画满整张图片；
    // 否则边缘像素半透明，放大显示时与背后内容混成暗边。
    // The rounded-up image exceeds the stage by up to one image pixel; base and
    // glows must cover the whole image. Otherwise the edge texels are translucent
    // and blend into a dark rim once upscaled.
    final paintRect = Rect.fromLTWH(0, 0, width / scale, height / scale);
    final baseColor = widget.baseColor;
    if (baseColor != null) {
      canvas.drawRect(paintRect, Paint()..color = baseColor);
    }
    for (final glow in widget.glows) {
      final shader = RadialGradient(
        center: glow.center,
        radius: glow.radius,
        colors: [glow.color, glow.color.withValues(alpha: 0)],
        stops: [0.0, glow.falloff],
      ).createShader(rect);
      canvas.drawRect(paintRect, Paint()..shader = shader);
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
      dpr * _bakeScale,
    );
    _blurredSource = _image;
    _blurredSize = size;
    _blurredDpr = dpr;
    _blurredSigma = sigma;
    _blurredSaturation = widget.blurSaturation;
    return _blurredImage;
  }

  /// 在图片像素下先饱和再模糊，与玻璃卡片的 compose 顺序一致。
  /// Applies saturation then blur in image pixels, matching the glass compose order.
  ///
  /// [scale] 为每个逻辑像素占用的图片像素数。
  /// [scale] is the number of image pixels per logical pixel.
  ui.Image? _bakeBlurredImage(
    ui.Image source,
    double sigma,
    double saturation,
    double scale,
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
        sigmaX: sigma * scale,
        sigmaY: sigma * scale,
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
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _trackStage(size, dpr);
        // 无光晕时底色用纯色绘制，避免为纯色分配整窗图片。
        // Without glows, paint the base color directly to avoid a full-window image.
        if (widget.glows.isEmpty) {
          final baseColor = widget.baseColor;
          if (baseColor == null) {
            return child ?? const SizedBox.shrink();
          }
          return ColoredBox(color: baseColor, child: child);
        }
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
                // 烘焙图低于设备分辨率，按双线性放大。
                // The baked image is below device resolution; upscale it bilinearly.
                filterQuality: FilterQuality.low,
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
          // 采样方按该比例把逻辑坐标换算成图片像素。
          // Samplers convert logical coordinates to image pixels with this ratio.
          dpr: dpr * _bakeScale,
          sigma: sigma,
          saturation: widget.blurSaturation,
          originKey: _originKey,
          child: stack,
        );
      },
    );
  }
}
