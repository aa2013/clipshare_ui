import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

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
    final gradientOn = context.cMaterial.resolveGradient(null);
    return _MeshSurface(
      baseColor: base ? colors.stageBase : null,
      glows: gradientOn ? (glows ?? defaultGlows(colors)) : const [],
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
    this.child,
  });

  final Color? baseColor;
  final List<CMeshGlow> glows;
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

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  /// 返回目标画笔尺寸对应的背景图；尺寸、DPR、底色或光晕变化时重建。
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

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    // 无光晕时底色用纯色绘制，避免为纯色分配整窗图片。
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
        final image = _ensureImage(constraints.biggest, dpr);
        if (image == null) {
          return child ?? const SizedBox.shrink();
        }
        return Stack(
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
      },
    );
  }
}
