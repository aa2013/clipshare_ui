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

  /// 已按 DPR 烘焙、包含饱和度的背景图。
  /// Backdrop image baked at the device pixel ratio, saturation included.
  final ui.Image image;

  /// 烘焙时使用的设备像素比。
  /// Device pixel ratio used for baking.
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
