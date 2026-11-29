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
    return CustomPaint(
      painter: _MeshPainter(
        baseColor: base ? colors.stageBase : null,
        glows: gradientOn ? (glows ?? defaultGlows(colors)) : const [],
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
