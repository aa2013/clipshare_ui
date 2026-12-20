import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _stageSize = Size(320, 240);
const _panelSize = Size(200, 100);
const _background = Color(0xFFFF4040);
const _shadows = [
  BoxShadow(color: Color(0x80000000), offset: Offset(0, 8), blurRadius: 12),
];
// 面板中心正下方 54：下沿之外 4。
// 54 below the panel center: 4 beyond the bottom edge.
const _belowPanel = Offset(0, 54);
final _boundaryKey = GlobalKey();

/// 记录调用的画布：统计离屏图层、阴影绘制与抠掉面板范围的次数。
/// Recording canvas: counts offscreen layers, shadow draws and panel knock-outs.
class _SpyCanvas extends Fake implements Canvas {
  var layers = 0;
  var shadows = 0;
  var knockouts = 0;

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    layers++;
  }

  @override
  void drawRRect(RRect rrect, Paint paint) {
    if (paint.blendMode == BlendMode.clear) {
      knockouts++;
      return;
    }
    shadows++;
  }

  @override
  void restore() {}
}

/// 在纯色底上渲染带阴影的玻璃面，返回它的阴影画笔。
/// Pumps a glass surface with shadows over a solid background and returns its shadow painter.
Future<CustomPainter> _pump(WidgetTester tester, {Color? color, Gradient? gradient}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: CTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox.fromSize(
            size: _stageSize,
            child: RepaintBoundary(
              key: _boundaryKey,
              child: ColoredBox(
                color: _background,
                child: Center(
                  child: CGlassSurface(
                    color: color,
                    gradient: gradient,
                    boxShadow: _shadows,
                    child: SizedBox.fromSize(size: _panelSize),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final painter = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter.runtimeType.toString().contains('ShadowPainter'),
  );
  return tester.widget<CustomPaint>(painter).painter!;
}

/// 读取舞台内指定位置的颜色。
/// Reads the color at the given position in the stage.
Future<Color> _pixelAt(WidgetTester tester, Offset position) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  final color = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      final index = (position.dy.round() * image.width + position.dx.round()) * 4;
      return Color.fromARGB(
        bytes.getUint8(index + 3),
        bytes.getUint8(index),
        bytes.getUint8(index + 1),
        bytes.getUint8(index + 2),
      );
    } finally {
      image.dispose();
    }
  });
  return color!;
}

void main() {
  testWidgets('CGlassSurface 不透明填充的阴影直接画在面板下方', (tester) async {
    // An opaque fill paints shadows directly, beneath the panel.
    const fill = Color(0xFFF4F6FF);
    final painter = await _pump(tester, color: fill);
    final canvas = _SpyCanvas();
    painter.paint(canvas, const Size(300, 240));
    expect(canvas.layers, 0);
    expect(canvas.shadows, _shadows.length);
    expect(await _pixelAt(tester, _stageSize.center(Offset.zero)), fill);
    // 面板下沿之外仍被阴影压暗。
    // The area just below the panel is still darkened by the shadow.
    final below = await _pixelAt(
      tester,
      _stageSize.center(Offset.zero) + _belowPanel,
    );
    expect(below.r, lessThan(_background.r - 0.15));
  });

  testWidgets('CGlassSurface 不透明渐变同样直接绘制阴影', (tester) async {
    // An opaque gradient also paints shadows directly.
    final painter = await _pump(
      tester,
      gradient: const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFE8ECF8)]),
    );
    final canvas = _SpyCanvas();
    painter.paint(canvas, const Size(300, 240));
    expect(canvas.layers, 0);
    expect(canvas.shadows, _shadows.length);
  });

  testWidgets('CGlassSurface 半透明填充仍画进离屏图层并抠掉面板范围', (tester) async {
    // A translucent fill keeps the offscreen layer and knocks out the panel area.
    final painter = await _pump(tester, color: const Color(0x80FFFFFF));
    final canvas = _SpyCanvas();
    painter.paint(canvas, const Size(300, 240));
    expect(canvas.layers, 1);
    expect(canvas.shadows, _shadows.length);
    expect(canvas.knockouts, 1);
  });
}
