import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

/// 构建带快照边界的测试外壳，并在帧后回调里执行 [onReady]。
/// Builds a test shell with a snapshot boundary and runs [onReady] with its context.
Future<void> _pumpBoundary(
  WidgetTester tester,
  void Function(BuildContext context) onReady,
) async {
  late BuildContext capturedContext;
  await tester.pumpWidget(
    MaterialApp(
      home: CBackdropSnapshotBoundary(
        child: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
  await tester.pump();
  onReady(capturedContext);
}

void main() {
  testWidgets('静态快照层直接绘制烘焙好的小图，不跑实时滤镜', (tester) async {
    final image = await _testImage();
    addTearDown(image.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: CBackdropSnapshot(image: image),
          ),
        ),
      ),
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.byType(Opacity), findsNothing);
    expect(find.byType(RawImage), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('快照层不拦截指针事件，下层点击目标仍可命中', (tester) async {
    final image = await _testImage();
    addTearDown(image.dispose);
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                tapped = true;
              },
              child: const SizedBox.expand(),
            ),
            CBackdropSnapshot(image: image),
          ],
        ),
      ),
    );
    await tester.tapAt(const Offset(10, 10));
    expect(tapped, isTrue);
  });

  testWidgets('快照层的不透明度调制到绘制结果', (tester) async {
    final image = await _testImage();
    addTearDown(image.dispose);
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: SizedBox(
              width: 24,
              height: 24,
              child: CBackdropSnapshot(image: image, opacity: 0.5),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final rendered = await tester.runAsync(() => boundary.toImage());
    addTearDown(() => rendered?.dispose());
    expect(rendered, isNotNull);
    final renderedImage = rendered!;
    final bytes = await tester.runAsync(() => renderedImage.toByteData(format: ui.ImageByteFormat.rawRgba));
    expect(bytes, isNotNull);
    final data = bytes!.buffer.asUint8List();
    // 白色图按 50% 调制：中心像素的透明度应减半，而非保持不透明。
    final center = ((renderedImage.height ~/ 2) * renderedImage.width + renderedImage.width ~/ 2) * 4;
    expect(data[center + 3], closeTo(128, 4));
  });

  testWidgets('不在快照边界内时捕获返回 null', (tester) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          capturedContext = context;
          return const SizedBox.shrink();
        },
      ),
    );
    expect(CBackdropSnapshotBoundary.capture(capturedContext), isNull);
    expect(
      CBackdropSnapshotBoundary.captureBlurred(capturedContext, sigma: 2.5),
      isNull,
    );
  });

  testWidgets('快照边界内可捕获当前画面', (tester) async {
    CBackdropSnapshotData? captured;
    await _pumpBoundary(tester, (context) {
      captured = CBackdropSnapshotBoundary.capture(context);
    });
    addTearDown(() => captured?.dispose());
    expect(captured, isNotNull);
    // 默认 1/4 采样：尺寸应明显小于测试窗口。
    // Default 1/4 sampling keeps the image much smaller than the test window.
    expect(captured!.image.width, lessThan(tester.view.physicalSize.width));
  });

  testWidgets('快照边界内可捕获并烘焙模糊小图', (tester) async {
    CBackdropSnapshotData? raw;
    CBackdropSnapshotData? blurred;
    await _pumpBoundary(tester, (context) {
      raw = CBackdropSnapshotBoundary.capture(context);
      blurred = CBackdropSnapshotBoundary.captureBlurred(context, sigma: 4);
    });
    addTearDown(() {
      raw?.dispose();
      blurred?.dispose();
    });
    expect(blurred, isNotNull);
    expect(raw, isNotNull);
    final blurredImage = blurred!.image;
    final rawImage = raw!.image;
    expect(blurredImage.width, rawImage.width);
    expect(blurredImage.height, rawImage.height);
    expect(blurred!.pixelRatio, raw!.pixelRatio);
  });

  testWidgets('烘焙模糊会把黑白边界过渡成灰阶', (tester) async {
    CBackdropSnapshotData? blurred;
    late BuildContext capturedContext;
    // 左黑右白的强对比画面，模糊后分界处应出现中间灰度。
    // A hard black/white split must produce intermediate gray after blurring.
    await tester.pumpWidget(
      MaterialApp(
        home: CBackdropSnapshotBoundary(
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return ColoredBox(
                color: const Color(0xFFFFFFFF),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    child: ColoredBox(color: const Color(0xFF000000)),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    blurred = CBackdropSnapshotBoundary.captureBlurred(capturedContext, sigma: 3);
    addTearDown(() => blurred?.dispose());
    expect(blurred, isNotNull);
    // toByteData 需要真实异步读取，widget 测试的假异步下会挂起。
    // toByteData needs real async work, which fake-async widget tests do not drive.
    final bytes = await tester.runAsync(() => blurred!.image.toByteData(format: ui.ImageByteFormat.rawRgba));
    expect(bytes, isNotNull);
    final data = bytes!.buffer.asUint8List();
    var intermediate = 0;
    for (var i = 0; i < data.length; i += 4) {
      final value = data[i];
      if (value > 16 && value < 239) {
        intermediate++;
      }
    }
    expect(intermediate, greaterThan(0));
  });
}
