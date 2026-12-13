import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _surfaceSigma = 10.0;
const _surfaceSaturation = 1.5;
const _itemExtent = 100.0;
const _imageWidth = 800.0;
const _imageHeight = 600.0;
const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

/// 上半红、下半蓝的背景图，用颜色判断玻璃卡片采样到的区域。
/// Backdrop split into red (top) and blue (bottom); the color reveals the sampled region.
ui.Image _createSplitImage() {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _imageWidth, _imageHeight / 2),
    Paint()..color = _red,
  );
  canvas.drawRect(
    const Rect.fromLTWH(0, _imageHeight / 2, _imageWidth, _imageHeight / 2),
    Paint()..color = _blue,
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    _imageWidth.toInt(),
    _imageHeight.toInt(),
  );
  picture.dispose();
  return image;
}

/// 读取边界内指定位置的颜色。
/// Reads the color at the given position inside the boundary.
Future<Color> _pixelAt(
  WidgetTester tester,
  GlobalKey boundaryKey,
  Offset position,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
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

/// 玻璃列表：每项都是采样预模糊背景的玻璃面。
/// Glass list whose items sample the pre-blurred backdrop.
class _GlassList extends StatelessWidget {
  const _GlassList({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      itemExtent: _itemExtent,
      itemCount: 20,
      itemBuilder: (context, index) => CGlassSurface(
        color: Colors.transparent,
        sigma: _surfaceSigma,
        borderRadius: BorderRadius.zero,
        child: const SizedBox.expand(),
      ),
    );
  }
}

void main() {
  testWidgets('滚动后玻璃卡片重新采样背景', (tester) async {
    // Glass surfaces resample the backdrop after scrolling.
    final image = _createSplitImage();
    addTearDown(image.dispose);
    final boundaryKey = GlobalKey();
    final originKey = GlobalKey();
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: CGlassBackdropScope(
            image: image,
            dpr: 1,
            sigma: _surfaceSigma,
            saturation: _surfaceSaturation,
            originKey: originKey,
            child: RepaintBoundary(
              key: boundaryKey,
              child: Stack(
                key: originKey,
                fit: StackFit.expand,
                children: [_GlassList(controller: controller)],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 滚动前该位置由第一项覆盖，采样图上半部（红）。
    // Before scrolling the point is covered by the first item and samples red.
    const probe = Offset(400, 50);
    expect(await _pixelAt(tester, boundaryKey, probe), _red);

    // 滚动后该位置由原本位于 y=300..400 的项覆盖；正确采样仍是红。
    // After scrolling the point is covered by the item that used to sit at 300..400;
    // a correct resample is still red, a stale sample would keep its old blue.
    controller.jumpTo(300);
    await tester.pump();

    expect(await _pixelAt(tester, boundaryKey, probe), _red);
  });

  testWidgets('祖先平移后玻璃卡片重新采样背景', (tester) async {
    // Glass surfaces resample the backdrop after an ancestor translate.
    final image = _createSplitImage();
    addTearDown(image.dispose);
    final boundaryKey = GlobalKey();
    final originKey = GlobalKey();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final translate = ValueNotifier<double>(0);
    addTearDown(translate.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: CGlassBackdropScope(
            image: image,
            dpr: 1,
            sigma: _surfaceSigma,
            saturation: _surfaceSaturation,
            originKey: originKey,
            child: RepaintBoundary(
              key: boundaryKey,
              child: Stack(
                key: originKey,
                fit: StackFit.expand,
                children: [
                  ValueListenableBuilder<double>(
                    valueListenable: translate,
                    builder: (context, dy, child) {
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: child,
                      );
                    },
                    child: _GlassList(controller: controller),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const probe = Offset(400, 450);
    expect(await _pixelAt(tester, boundaryKey, probe), _blue);

    // 整体下移 400 后，探针位置由第一项覆盖，应采样图下半部（蓝）；
    // 若沿用旧的红色采样则说明没有跟随平移重绘。
    // Moving everything down by 400 puts the first item under the probe, which
    // must sample blue; keeping the old red sample means it did not resample.
    translate.value = 400;
    await tester.pump();
    await tester.pump();

    expect(await _pixelAt(tester, boundaryKey, probe), _blue);
  });

  testWidgets('主题切换后重新烘焙预模糊背景', (tester) async {
    // The pre-blurred backdrop rebakes after a theme change.
    Widget buildApp(bool dark) {
      return MaterialApp(
        theme: dark ? CTheme.dark() : CTheme.light(),
        home: Scaffold(
          body: CMeshBackground(
            child: CGlassMeshBackdrop(child: const SizedBox.expand()),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp(false));
    await tester.pumpAndSettle();
    final lightData = tester.widget<CGlassBackdropData>(
      find.byType(CGlassBackdropData),
    );
    final lightBase = tester.widget<RawImage>(find.byType(RawImage)).image;

    await tester.pumpWidget(buildApp(true));
    await tester.pumpAndSettle();
    final darkData = tester.widget<CGlassBackdropData>(
      find.byType(CGlassBackdropData),
    );
    final darkBase = tester.widget<RawImage>(find.byType(RawImage)).image;

    // 底色图随主题重建。
    // The base backdrop rebakes with the theme.
    expect(darkBase, isNot(same(lightBase)));
    // 预模糊图必须跟随源图重建，否则玻璃卡片仍会采样旧主题的背景。
    // The pre-blurred image must follow its source; otherwise glass cards keep
    // sampling the previous theme's backdrop.
    expect(darkData.image, isNot(same(lightData.image)));
  });
}
