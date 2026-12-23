import 'dart:async';
import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 等待瞬态浮层收起并完成干净帧绘制；由测试手动驱动帧直到 future 完成。
/// Waits for transient overlays to clear and a clean frame to paint, driving
/// frames manually until the future completes.
Future<void> _dismissAndWait(WidgetTester tester, BuildContext context) async {
  var done = false;
  final future = CTransientOverlay.dismissAndWait(context);
  unawaited(future.whenComplete(() => done = true));
  for (var i = 0; i < 5 && !done; i++) {
    await tester.pump();
  }
  expect(done, isTrue);
  await future;
}

/// 带主题的测试宿主，返回宿主 context。
/// Themed test host returning its host context.
Future<BuildContext> _pumpHost(WidgetTester tester, Widget child) async {
  late BuildContext hostContext;
  await tester.pumpWidget(
    MaterialApp(
      theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
      home: Builder(
        builder: (context) {
          hostContext = context;
          return child;
        },
      ),
    ),
  );
  await tester.pump();
  return hostContext;
}

void main() {
  testWidgets('菜单打开时要求干净帧，dismissAndWait 立即移除并恢复干净态', (tester) async {
    final context = await _pumpHost(tester, const SizedBox.expand());
    await CContextMenuPanel.show(
      context,
      globalPosition: const Offset(300, 300),
      entries: const [CMenuEntry.item(label: 'Copy')],
    );
    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsOneWidget);
    expect(CTransientOverlay.needsCleanFrame(context), isTrue);

    await _dismissAndWait(tester, context);
    expect(find.byType(CContextMenuPanel), findsNothing);
    expect(CTransientOverlay.needsCleanFrame(context), isFalse);
  });

  testWidgets('菜单正常退场动画结束后清除干净帧需求', (tester) async {
    final context = await _pumpHost(tester, const SizedBox.expand());
    await CContextMenuPanel.show(
      context,
      globalPosition: const Offset(300, 300),
      entries: const [CMenuEntry.item(label: 'Copy')],
    );
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CContextMenuPanel), findsOneWidget);
    expect(CTransientOverlay.needsCleanFrame(context), isTrue);

    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsNothing);
    expect(CTransientOverlay.needsCleanFrame(context), isFalse);
  });

  testWidgets('Popover 参与瞬态浮层登记并支持立即收起', (tester) async {
    final context = await _pumpHost(
      tester,
      const Center(
        child: CPopover(
          triggerBuilder: _buildPopoverTrigger,
          contentBuilder: _buildPopoverContent,
        ),
      ),
    );
    await tester.tap(find.text('open-popover'));
    await tester.pumpAndSettle();
    expect(find.text('popover-body'), findsOneWidget);
    expect(CTransientOverlay.needsCleanFrame(context), isTrue);

    await _dismissAndWait(tester, context);
    expect(find.text('popover-body'), findsNothing);
    expect(CTransientOverlay.needsCleanFrame(context), isFalse);
  });

  testWidgets('CSelect 下拉参与瞬态浮层登记并支持立即收起', (tester) async {
    final context = await _pumpHost(
      tester,
      Center(
        child: CSelect<int>(
          value: 1,
          options: const [
            CSelectOption(value: 1, label: 'One'),
            CSelectOption(value: 2, label: 'Two'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('One').first);
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    expect(CTransientOverlay.needsCleanFrame(context), isTrue);

    await _dismissAndWait(tester, context);
    expect(find.text('Two'), findsNothing);
    expect(CTransientOverlay.needsCleanFrame(context), isFalse);
  });

  testWidgets('Tooltip 参与瞬态浮层登记并支持立即收起', (tester) async {
    final context = await _pumpHost(
      tester,
      const Center(child: CTooltip(message: 'tip', child: Text('target'))),
    );
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.text('tip'), findsOneWidget);
    expect(CTransientOverlay.needsCleanFrame(context), isTrue);

    await _dismissAndWait(tester, context);
    expect(find.text('tip'), findsNothing);
    expect(CTransientOverlay.needsCleanFrame(context), isFalse);
  });

  testWidgets('dismissAndWait 后的背景快照不包含被收起的瞬态浮层', (tester) async {
    late BuildContext hostContext;
    late OverlayState overlay;
    late OverlayEntry entry;
    late CTransientOverlayHandle handle;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: CBackdropSnapshotBoundary(
          child: Builder(
            builder: (context) {
              hostContext = context;
              return const ColoredBox(
                color: Color(0xFFFFFFFF),
                child: SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    overlay = Overlay.of(hostContext);
    entry = OverlayEntry(
      builder: (_) => const ColoredBox(color: Color(0xFF000000)),
    );
    overlay.insert(entry);
    handle = CTransientOverlay.register(
      overlay: overlay,
      dismissNow: () {
        scheduleMicrotask(() {
          handle.markRemoved();
          entry.remove();
        });
      },
    );
    await tester.pump();
    expect(CTransientOverlay.needsCleanFrame(hostContext), isTrue);

    await _dismissAndWait(tester, hostContext);
    expect(CTransientOverlay.needsCleanFrame(hostContext), isFalse);

    final image = CBackdropSnapshotBoundary.captureBlurred(
      hostContext,
      sigma: 0.01,
    );
    expect(image, isNotNull);
    addTearDown(image!.dispose);
    final bytes = await tester.runAsync(
      () => image.image.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    expect(bytes, isNotNull);
    final data = bytes!.buffer.asUint8List();
    var darkPixels = 0;
    for (var i = 0; i < data.length; i += 4) {
      if (data[i] < 240 || data[i + 1] < 240 || data[i + 2] < 240) {
        darkPixels++;
      }
    }
    expect(darkPixels, 0);
  });
}

/// Popover 触发件。
/// Popover trigger.
Widget _buildPopoverTrigger(BuildContext context, bool open, VoidCallback toggle) {
  return TextButton(onPressed: toggle, child: const Text('open-popover'));
}

/// Popover 内容。
/// Popover content.
Widget _buildPopoverContent(BuildContext context, VoidCallback close) {
  return const Text('popover-body');
}
