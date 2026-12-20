import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// CSS saturate() 同源饱和度矩阵。
/// CSS saturate()-equivalent saturation matrix.
List<double> cGlassSaturationMatrix(double s) {
  return <double>[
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
  ];
}

/// 玻璃背景滤镜，先套 CSS saturate() 同源矩阵再模糊。
/// Glass backdrop filter; applies a CSS saturate() matrix then blurs.
ui.ImageFilter cGlassBackdropFilter(double sigma, double saturation) {
  final blur = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
  if ((saturation - 1).abs() < 0.01) {
    return blur;
  }
  return ui.ImageFilter.compose(
    outer: blur,
    inner: ColorFilter.matrix(cGlassSaturationMatrix(saturation)),
  );
}

/// 预模糊背景数据，由 mesh 背景在根部提供。
///
/// 仅描述背景图与坐标映射，不表示子树可以使用；需要采样预模糊背景的
/// 区域必须再包一层 [CGlassMeshBackdrop]。
/// Pre-blurred backdrop data provided by the mesh background at the root.
///
/// It only describes the image and its coordinate mapping; descendants must be
/// wrapped in [CGlassMeshBackdrop] before they may sample it.
class CGlassBackdropData extends InheritedWidget {
  const CGlassBackdropData({
    super.key,
    required this.image,
    required this.dpr,
    required this.sigma,
    required this.saturation,
    required this.originKey,
    required super.child,
  });

  /// 包含饱和度的预模糊背景图。
  /// Pre-blurred backdrop image, saturation included.
  final ui.Image image;

  /// 背景图每个逻辑像素对应的图片像素数，即设备像素比乘以烘焙缩放。
  /// Image pixels per logical pixel in the backdrop image: the device pixel
  /// ratio times the bake scale.
  final double dpr;

  /// 烘焙时使用的模糊半径与饱和度，用于与卡片参数比对。
  /// Blur radius and saturation used for baking, compared with card settings.
  final double sigma;
  final double saturation;

  /// 背景图左上角对应的 render object。
  /// Render object that the top-left corner of the image maps to.
  final GlobalKey originKey;

  static CGlassBackdropData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CGlassBackdropData>();
  }

  @override
  bool updateShouldNotify(CGlassBackdropData oldWidget) {
    return oldWidget.image != image ||
        oldWidget.dpr != dpr ||
        oldWidget.sigma != sigma ||
        oldWidget.saturation != saturation ||
        oldWidget.originKey != originKey;
  }
}

/// 允许子树采样预模糊背景的范围。
///
/// 只包在背后仅有 mesh 背景的子树外层；弹层、菜单等挂在 Overlay 上的玻璃面
/// 不在该子树内，会继续使用实时 BackdropFilter。
/// Enables pre-blurred backdrop sampling for a subtree.
///
/// Wrap only subtrees whose glass surfaces sit directly on the mesh background.
/// Overlays such as menus and dialogs are mounted outside this subtree and keep
/// using the live [BackdropFilter].
class CGlassMeshBackdrop extends StatelessWidget {
  const CGlassMeshBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = CGlassBackdropData.maybeOf(context);
    if (data == null) {
      return child;
    }
    return CGlassBackdropScope(
      image: data.image,
      dpr: data.dpr,
      sigma: data.sigma,
      saturation: data.saturation,
      originKey: data.originKey,
      child: child,
    );
  }
}

/// 已启用的预模糊背景。
///
/// 由 [CGlassMeshBackdrop] 提供给子树，玻璃组件据此直接采样背景图。
/// Enabled pre-blurred backdrop.
///
/// Provided to a subtree by [CGlassMeshBackdrop]; glass widgets sample the
/// backdrop image directly instead of capturing it per surface.
class CGlassBackdropScope extends InheritedWidget {
  const CGlassBackdropScope({
    super.key,
    required this.image,
    required this.dpr,
    required this.sigma,
    required this.saturation,
    required this.originKey,
    required super.child,
  });

  final ui.Image image;

  /// 背景图每个逻辑像素对应的图片像素数，即设备像素比乘以烘焙缩放。
  /// Image pixels per logical pixel in the backdrop image: the device pixel
  /// ratio times the bake scale.
  final double dpr;

  final double sigma;
  final double saturation;
  final GlobalKey originKey;

  static CGlassBackdropScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CGlassBackdropScope>();
  }

  @override
  bool updateShouldNotify(CGlassBackdropScope oldWidget) {
    return oldWidget.image != image ||
        oldWidget.dpr != dpr ||
        oldWidget.sigma != sigma ||
        oldWidget.saturation != saturation ||
        oldWidget.originKey != originKey;
  }
}

/// 标记子树下方为不透明填充面的范围。
///
/// 范围内的玻璃面背后只有这块纯色或渐变填充，实时抓取背景做模糊没有可见收益：
/// 着色仍按模糊态取色，只跳过实时背景滤镜。填充完全不透明的 [CGlassSurface]
/// 会自动提供该范围；已知背景是不透明填充的容器也可以自行包一层。
/// Marks a subtree whose backdrop is a fully opaque fill.
///
/// Inside this scope a glass surface only has that solid or gradient fill behind
/// it, so capturing a live blur changes nothing visible: the tint still uses the
/// blur-enabled color while the live backdrop filter is skipped. A
/// [CGlassSurface] with a fully opaque fill provides this scope automatically;
/// containers that know their backdrop is an opaque fill may wrap one too.
class CGlassOpaqueBackdropScope extends InheritedWidget {
  const CGlassOpaqueBackdropScope({super.key, required super.child});

  /// 返回上层的不透明背景范围；不在范围内时为 null。
  /// Returns the enclosing opaque backdrop scope, or null when outside one.
  static CGlassOpaqueBackdropScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CGlassOpaqueBackdropScope>();
  }

  @override
  bool updateShouldNotify(CGlassOpaqueBackdropScope oldWidget) {
    return false;
  }
}
