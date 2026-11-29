import 'package:flutter/material.dart';

/// 区间淡底带的端点裁剪模式。
enum CRangeBandEdge {
  /// 中间格：整格铺满。
  none,

  /// 起点格：只画内半带，带沿端点圆弧收边。
  start,

  /// 终点格：只画内半带，带沿端点圆弧收边。
  end,
}

/// 区间淡底带（web .cdate-band / .cmonth-band）：
/// 中间格整格铺满；端点格只画内半带，并把矩形带与端点圆的交集抠掉
/// （web 的径向遮罩 = 矩形减圆）——圆向格边缘收窄时，矩形带的直边
/// 会从弧线外露出两角楔形。相邻格用「端点半格 + 中间整格」拼成连续带，
/// 端点实色圆叠在带上方收圆。
class CRangeBand extends StatelessWidget {
  const CRangeBand({
    super.key,
    required this.color,
    required this.heightFactor,
    this.edge = CRangeBandEdge.none,
    this.cutRadius = 0,
  });

  final Color color;

  /// 带高占格高的比例（web 日格 35/37、月格 54/56），垂直居中
  final double heightFactor;

  final CRangeBandEdge edge;

  /// 端点圆半径（日格 18、月格 27），仅端点格需要
  final double cutRadius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CRangeBandPainter(
        color: color,
        heightFactor: heightFactor,
        edge: edge,
        cutRadius: cutRadius,
      ),
    );
  }
}

class _CRangeBandPainter extends CustomPainter {
  const _CRangeBandPainter({
    required this.color,
    required this.heightFactor,
    required this.edge,
    required this.cutRadius,
  });

  final Color color;
  final double heightFactor;
  final CRangeBandEdge edge;
  final double cutRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final bandHeight = size.height * heightFactor;
    final bandRect = Rect.fromLTWH(
      0,
      (size.height - bandHeight) / 2,
      size.width,
      bandHeight,
    );
    final paint = Paint()..color = color;
    if (edge == CRangeBandEdge.none) {
      canvas.drawRect(bandRect, paint);
      return;
    }
    // 端点圆心 = 格心；带只保留靠内的一半，再减掉圆盘，边缘即沿弧收边
    final center = size.center(Offset.zero);
    final halfRect = Rect.fromLTRB(
      edge == CRangeBandEdge.start ? center.dx : 0,
      bandRect.top,
      edge == CRangeBandEdge.end ? center.dx : size.width,
      bandRect.bottom,
    );
    final circle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: cutRadius));
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(halfRect), circle),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CRangeBandPainter old) =>
      old.color != color ||
      old.heightFactor != heightFactor ||
      old.edge != edge ||
      old.cutRadius != cutRadius;
}
