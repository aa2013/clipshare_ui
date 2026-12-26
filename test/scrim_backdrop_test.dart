import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 与主题遮罩同值的 10% 黑。
/// 10% black, matching the theme scrim.
const _tint = Color(0x1A000000);

/// 生成一张纯色测试图，作为背景快照输入。
/// Builds a solid test image used as a backdrop snapshot.
Future<ui.Image> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 8, 8),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  final picture = recorder.endRecording();
  return picture.toImage(8, 8);
}

/// 把遮罩层铺在整幅宿主上。
/// Stretches the scrim backdrop over the whole host.
Widget _host(Widget scrim) {
  return MaterialApp(
    home: Stack(
      fit: StackFit.expand,
      children: [const Placeholder(), scrim],
    ),
  );
}

/// 当前遮罩层的实时模糊滤镜。
/// The live blur filter of the current scrim backdrop.
ui.ImageFilter _blur(WidgetTester tester) {
  final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter;
  return filter as ui.ImageFilter;
}

/// 当前遮罩层绘制的遮罩色。
/// The tint drawn by the current scrim backdrop.
Color _frameTint(WidgetTester tester) {
  final box = find.descendant(
    of: find.byType(CScrimBackdrop),
    matching: find.byType(ColoredBox),
  );
  return tester.widget<ColoredBox>(box).color;
}

void main() {
  testWidgets('实时模糊的强度与遮罩色透明度随进度同步变化', (tester) async {
    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 1, sigma: 5, tint: _tint)));
    expect(_blur(tester), ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5));
    expect(_frameTint(tester).a, _tint.a);

    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 0.5, sigma: 5, tint: _tint)));
    expect(_blur(tester), ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5));
    expect(_frameTint(tester).a, closeTo(_tint.a * 0.5, 1e-9));

    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 0, sigma: 5, tint: _tint)));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(_frameTint(tester).a, 0);
  });

  testWidgets('进度越界时按 0~1 截断', (tester) async {
    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 2, sigma: 5, tint: _tint)));
    expect(_blur(tester), ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5));
    expect(_frameTint(tester).a, _tint.a);

    await tester.pumpWidget(_host(const CScrimBackdrop(progress: -1, sigma: 5, tint: _tint)));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(_frameTint(tester).a, 0);
  });

  testWidgets('模糊半径不大于 0 时只绘制遮罩色', (tester) async {
    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 1, sigma: 0, tint: _tint)));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(_frameTint(tester).a, _tint.a);
  });

  testWidgets('传入快照时绘制冻结画面，不挂实时滤镜', (tester) async {
    final image = await _testImage();
    addTearDown(image.dispose);
    await tester.pumpWidget(
      _host(
        CScrimBackdrop(
          progress: 0.5,
          sigma: 5,
          tint: _tint,
          snapshot: CBackdropSnapshotData(image: image, pixelRatio: 1),
        ),
      ),
    );
    expect(find.byType(CBackdropSnapshot), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(_frameTint(tester).a, closeTo(_tint.a * 0.5, 1e-9));
  });

  testWidgets('只绘制不拦截指针，下层点击目标仍可命中', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _host(
        Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                tapped = true;
              },
              child: const SizedBox.expand(),
            ),
            const CScrimBackdrop(progress: 1, sigma: 5, tint: _tint),
          ],
        ),
      ),
    );
    await tester.tapAt(const Offset(10, 10));
    expect(tapped, isTrue);
  });

  testWidgets('约束宽松时铺满父级', (tester) async {
    await tester.pumpWidget(_host(const CScrimBackdrop(progress: 1, sigma: 5, tint: _tint)));
    expect(tester.getSize(find.byType(CScrimBackdrop)), tester.view.physicalSize / tester.view.devicePixelRatio);
  });
}
