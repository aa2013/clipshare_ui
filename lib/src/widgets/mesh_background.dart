import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

/// 单团 mesh 光晕：径向渐变从 [color] 衰减到同 RGB 透明端点
/// （不用 Colors.transparent 作端点，避免非预乘插值边缘发灰）
class CMeshGlow {
  const CMeshGlow({
    required this.center,
    required this.color,
    this.radius = 0.8,
    this.falloff = 1,
  });

  /// 光晕中心（Alignment，-1 ~ 1）
  final Alignment center;
  final Color color;

  /// 半径，相对盒子最短边
  final double radius;

  /// 不透明度衰减完成的位置（0 ~ 1，同 CSS radial-gradient 的 transparent 停靠点）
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

/// Mesh 舞台背景：stage 底色 + 若干径向品牌光晕（web body::before 的 --mesh-glow 配方）。
/// 用 CustomPaint 而非 Stack 叠层——Stack 对非定位子项 loosen 约束、全定位子项
/// 在纵向无界上下文崩溃，CustomPaint 对布局零要求。
class CMeshBackground extends StatelessWidget {
  const CMeshBackground({super.key, this.glows, this.base = true, this.child});

  /// 自定义光晕；缺省 = 全站配方（左上青 → 中部蓝紫 → 右下主蓝）
  final List<CMeshGlow>? glows;

  /// 是否绘制 stageBase 兜底底色；叠在已有底色上时关掉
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
    return CustomPaint(
      painter: _MeshPainter(
        baseColor: base ? colors.stageBase : null,
        glows: glows ?? defaultGlows(colors),
      ),
      child: child,
    );
  }
}

class _MeshPainter extends CustomPainter {
  const _MeshPainter({this.baseColor, required this.glows});

  final Color? baseColor;
  final List<CMeshGlow> glows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (baseColor != null) {
      canvas.drawRect(rect, Paint()..color = baseColor!);
    }
    for (final glow in glows) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: glow.center,
            radius: glow.radius,
            colors: [glow.color, glow.color.withValues(alpha: 0)],
            stops: [0.0, glow.falloff],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_MeshPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      !listEquals(oldDelegate.glows, glows);
}
