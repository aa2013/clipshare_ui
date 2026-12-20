import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/frame_counter.dart';

/// 把 mesh 背景放进固定尺寸的盒子，DPR 固定为 2。
/// Places the mesh background in a box of the given size at a fixed DPR of 2.
Widget _buildStage(Size size) {
  return MaterialApp(
    theme: CTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(size: size, devicePixelRatio: 2),
      child: Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: CMeshBackground(
            child: CGlassMeshBackdrop(child: const SizedBox.expand()),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('预烘焙背景图按设备像素的 1/4 分辨率生成', (tester) async {
    // Baked backdrop images are a quarter of the device resolution.
    await tester.pumpWidget(_buildStage(const Size(400, 300)));
    await tester.pumpAndSettle();

    final base = tester.widget<RawImage>(find.byType(RawImage));
    final baseImage = base.image!;
    expect((baseImage.width, baseImage.height), (200, 150));
    expect(base.filterQuality, FilterQuality.low);

    final data = tester.widget<CGlassBackdropData>(find.byType(CGlassBackdropData));
    final blurred = data.image;
    expect((blurred.width, blurred.height), (200, 150));
    // 采样方按「DPR × 烘焙缩放」把逻辑坐标换算成图片像素。
    // Samplers convert logical coordinates with DPR times the bake scale.
    expect(data.dpr, 0.5);
  });

  testWidgets('烘焙图尺寸取整多出的边缘由底色填满', (tester) async {
    // The base color fills the rounded-up edge of the baked image.
    // 97.2 × 2 × 0.25 = 48.6 → 49，60.4 × 2 × 0.25 = 30.2 → 31。
    await tester.pumpWidget(_buildStage(const Size(97.2, 60.4)));
    await tester.pumpAndSettle();
    final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
    expect((image.width, image.height), (49, 31));

    final bytes = (await tester.runAsync(() => image.toByteData()))!;
    int alphaAt(int x, int y) => bytes.getUint8((y * image.width + x) * 4 + 3);
    // 最右一列与最下一行若未被画满会是半透明，放大显示时混成暗边。
    // A right column or bottom row left unpainted is translucent and blends into a dark rim when upscaled.
    for (final (x, y) in [(48, 0), (48, 15), (48, 30), (0, 30), (24, 30)]) {
      expect(alphaAt(x, y), 255, reason: 'pixel ($x, $y)');
    }
  });

  testWidgets('舞台尺寸停止变化后排水', (tester) async {
    // The mesh background drains frames once the stage size stops changing.
    final counter = FrameCounter(tester);
    await tester.pumpWidget(_buildStage(const Size(400, 300)));
    await tester.pump();

    // 排水定时器是纯定时器，需要显式推进时间；pumpAndSettle 也会推进时钟，
    // 定时器到期前不能用它判断是否有帧排队。
    // The drain timer is a plain timer and needs explicit time. pumpAndSettle also
    // advances the clock, so it cannot check for queued frames before the timer fires.
    await tester.pump(const Duration(milliseconds: 299));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(milliseconds: 1));
    // 定时器到期后先登记一次空闲检查，由下一帧确认没有后续帧再排水。
    // Once the timer fires an idle check is queued; the next frame drains when no further frame follows.
    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(await counter.flush(tester), greaterThanOrEqualTo(frameDrainCount));

    await tester.pumpWidget(_buildStage(const Size(410, 310)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(milliseconds: 1));
    expect(await counter.flush(tester), greaterThanOrEqualTo(frameDrainCount));

    // 尺寸不再变化时不重复排水。
    // No further drain while the size stays unchanged.
    await tester.pump(const Duration(seconds: 1));
    expect(await counter.flush(tester), 0);
  });

  testWidgets('帧活动停下之前推迟排水', (tester) async {
    // The drain waits while other animations keep scheduling frames.
    final counter = FrameCounter(tester);
    final controller = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 30),
    );
    addTearDown(controller.dispose);
    controller.repeat();
    await tester.pumpWidget(_buildStage(const Size(400, 300)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 动画持续排帧：每帧结束时都还有后续帧，只跑推进的这几帧。
    // The animation keeps scheduling frames; only the pumped frames run.
    expect(await counter.step(tester, 3, const Duration(milliseconds: 16)), 3);

    controller.stop();
    expect(await counter.flush(tester), greaterThanOrEqualTo(frameDrainCount));
  });
}
