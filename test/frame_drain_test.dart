import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/frame_counter.dart';

/// 搭建只有一个 Overlay 的应用并返回它。
/// Builds an app whose home is a single [Overlay] and returns it.
Future<OverlayState> _pumpOverlay(WidgetTester tester) async {
  late OverlayState overlay;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          overlay = Overlay.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return overlay;
}

void main() {
  testWidgets('按指定帧数连续调度，跑完后不再排队帧', (tester) async {
    // Schedules exactly the requested frame count, then stops queuing frames.
    final counter = FrameCounter(tester);
    drainFrames(3);
    expect(tester.binding.hasScheduledFrame, isTrue);

    expect(await counter.flush(tester), 3);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('不传帧数时按默认帧数调度', (tester) async {
    // Schedules the default frame count when none is given.
    final counter = FrameCounter(tester);
    drainFrames();

    expect(await counter.flush(tester), frameDrainCount);
  });

  testWidgets('帧数非正时不调度', (tester) async {
    // Schedules nothing for a non-positive frame count.
    final counter = FrameCounter(tester);
    drainFrames(0);
    drainFrames(-1);

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(await counter.flush(tester), 0);
  });

  testWidgets('移除浮层条目后排水', (tester) async {
    // Removing an overlay entry drains frames.
    final counter = FrameCounter(tester);
    final overlay = await _pumpOverlay(tester);
    final entry = OverlayEntry(builder: (context) => const SizedBox());
    overlay.insert(entry);
    await tester.pump();
    expect(entry.mounted, isTrue);

    removeOverlayEntry(entry);
    await tester.pump();

    expect(entry.mounted, isFalse);
    expect(await counter.flush(tester), greaterThanOrEqualTo(frameDrainCount - 1));
  });
}
