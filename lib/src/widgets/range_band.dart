import 'package:material_ui/material_ui.dart';

/// 区间淡底带的端点裁剪模式。
/// Edge clipping mode for the range band.
enum CRangeBandEdge {
  /// 中间格：整格铺满。
  /// Middle cell: band fills the whole cell.
  none,

  /// 起点格：只画内半带。
  /// Start cell: draws only the inner half band.
  start,

  /// 终点格：只画内半带。
  /// End cell: draws only the inner half band.
  end,
}

/// 区间淡底带，端点沿圆弧收边。
/// Range band with arc-cut ends.
class CRangeBand extends StatelessWidget {
  const CRangeBand({
    super.key,
    required this.color,
    required this.heightFactor,
    this.edge = CRangeBandEdge.none,
    this.cutRadius = 0,
  });

  final Color color;

  /// 带高占格高的比例。
  /// Band height as a fraction of the cell.
  final double heightFactor;

  final CRangeBandEdge edge;

  /// 端点圆半径。
  /// End-circle radius.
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
