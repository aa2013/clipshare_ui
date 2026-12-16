import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Center(
        child: CTooltip(message: 'tip', child: child),
      ),
    ),
  );
}

/// 悬停到唯一提示目标并推进到浮层可见。
/// Hover the only tooltip target and advance until the panel is visible.
Future<void> _openTips(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  await gesture.moveTo(tester.getCenter(find.byType(CTooltip)));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}

void main() {
  testWidgets('悬停显示提示，移出后延迟隐藏', (tester) async {
    // Hover shows the panel; leaving lingers for the exit duration before hiding.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();

    await gesture.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);
    // 浮层首帧保持透明直到确定最终方位，需再推进一帧才能测量跟随层位置。
    // The panel stays transparent for one frame until its placement resolves;
    // advance one more frame before measuring the follower's position.
    await tester.pump();
    // 默认显示在目标下方。
    // Defaults to below the target.
    expect(
      tester.getRect(find.byType(CGlassSurface)).top,
      greaterThan(tester.getRect(find.text('target')).bottom),
    );

    await gesture.moveTo(const Offset(600, 600));
    await tester.pump();
    expect(find.text('tip'), findsOneWidget);
    // 默认保留 100ms 后再收起。
    // Lingers for the default 100ms exit duration before hiding.
    await tester.pump(const Duration(milliseconds: 99));
    expect(find.text('tip'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('tip'), findsNothing);
  });

  testWidgets('下方空间不足时翻到上方', (tester) async {
    // Flips above when there is no room below.
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CTooltip(message: 'tip', child: Text('target')),
          ),
        ),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.text('tip'), findsOneWidget);
    expect(
      tester.getRect(find.byType(CGlassSurface)).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('target')).top),
    );
  });

  testWidgets('长按显示提示，松手后保留 showDuration 再隐藏', (tester) async {
    // Long press shows the panel; releasing lingers for showDuration before hiding.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('tip'), findsOneWidget);
    // 松手后默认保留 1500ms 再收起。
    // Keeps the panel visible for the default 1500ms after release.
    await tester.pump(const Duration(milliseconds: 1499));
    expect(find.text('tip'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('tip'), findsNothing);
  });

  testWidgets('长按松手后的保留期内按下任意位置立即隐藏', (tester) async {
    // Tapping anywhere during the post-release linger hides the panel immediately.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    await gesture.up();
    await tester.pump();
    expect(find.text('tip'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.text('tip'), findsNothing);
  });

  testWidgets('鼠标长按不会重新触发提示', (tester) async {
    // Mouse long press never triggers the tooltip; mice rely on hover only.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);

    // 按下时浮层因按下即关收起；继续按住超过长按阈值也不会重新显示。
    // Pointer down dismisses the panel; holding past the long-press threshold must not re-show it.
    await gesture.down(tester.getCenter(find.text('target')));
    await tester.pump();
    expect(find.text('tip'), findsNothing);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    expect(find.text('tip'), findsNothing);

    await gesture.up();
    await tester.pump();
  });

  testWidgets('自定义触摸保留时长与鼠标移出延迟', (tester) async {
    // Custom showDuration and exitDuration control touch release and mouse exit linger.
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Center(
            child: CTooltip(
              message: 'tip',
              showDuration: Duration(milliseconds: 400),
              exitDuration: Duration(milliseconds: 250),
              child: Text('target'),
            ),
          ),
        ),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await tester.pump();
    await mouse.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);

    await mouse.moveTo(const Offset(600, 600));
    await tester.pump(const Duration(milliseconds: 249));
    expect(find.text('tip'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('tip'), findsNothing);

    final touch = await tester.startGesture(
      tester.getCenter(find.text('target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);
    await touch.up();
    await tester.pump(const Duration(milliseconds: 399));
    expect(find.text('tip'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('tip'), findsNothing);
  });

  testWidgets('长按被指针取消后提示也会隐藏', (tester) async {
    // Pointer cancellation skips onLongPressEnd, so the panel must still hide.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);
    await gesture.cancel();
    await tester.pump();
    expect(find.text('tip'), findsNothing);
  });

  testWidgets('浮层外调用方可用自定义宿主显示提示', (tester) async {
    // Callers outside the Navigator overlay can resolve a custom host.
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        builder: (context, child) => Column(
          children: [
            CTooltip(
              message: 'tip',
              overlayResolver: () => navigatorKey.currentState?.overlay,
              child: const Text('target'),
            ),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        ),
        home: const Scaffold(body: Text('page')),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('target')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(find.text('tip'), findsOneWidget);
  });

  testWidgets('文案为空或 null 时不显示提示', (tester) async {
    // Null or empty message never shows a panel.
    for (final message in <String?>[null, '']) {
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
          home: Scaffold(
            body: Center(
              child: CTooltip(message: message, child: const Text('target')),
            ),
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text('target')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('target'), findsOneWidget);
      expect(find.byType(CGlassSurface), findsNothing);
      await gesture.removePointer();
    }
  });

  testWidgets('靠左边缘时水平贴边且不溢出', (tester) async {
    // Pins the panel to the left edge inset when anchored at the left edge.
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 16),
              child: CTooltip(
                message: 'tip',
                child: SizedBox(width: 8, height: 8),
              ),
            ),
          ),
        ),
      ),
    );

    await _openTips(tester);
    final rect = tester.getRect(find.byType(CGlassSurface));
    expect(rect.left, closeTo(8.0, 0.01));
    expect(rect.right, lessThanOrEqualTo(800.0 - 8.0 + 0.01));
  });

  testWidgets('靠右边缘时水平贴边且不溢出', (tester) async {
    // Pins the panel to the right edge inset when anchored at the right edge.
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsets.only(right: 16),
              child: CTooltip(
                message: 'tip',
                child: SizedBox(width: 8, height: 8),
              ),
            ),
          ),
        ),
      ),
    );

    await _openTips(tester);
    final rect = tester.getRect(find.byType(CGlassSurface));
    expect(rect.left, greaterThanOrEqualTo(8.0));
    expect(rect.right, closeTo(800.0 - 8.0, 0.01));
  });

  testWidgets('文案超出可用宽度时换行并贴边', (tester) async {
    // Wraps the message when it exceeds the available viewport width.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 16),
              child: CTooltip(
                message:
                    'this is a very long tooltip message that cannot fit on one line in a narrow viewport',
                child: SizedBox(width: 8, height: 8),
              ),
            ),
          ),
        ),
      ),
    );

    await _openTips(tester);
    final rect = tester.getRect(find.byType(CGlassSurface));
    expect(rect.left, greaterThanOrEqualTo(8.0));
    expect(rect.right, lessThanOrEqualTo(360.0 - 8.0 + 0.01));
    expect(rect.height, greaterThan(30.0));
  });

  testWidgets('左右放置靠底边时垂直贴边', (tester) async {
    // Clamps the cross axis when side placements sit near the bottom edge.
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: EdgeInsets.only(right: 16, bottom: 4),
              child: CTooltip(
                message: 'tip',
                placement: CTooltipPlacement.left,
                child: SizedBox(width: 8, height: 8),
              ),
            ),
          ),
        ),
      ),
    );

    await _openTips(tester);
    final rect = tester.getRect(find.byType(CGlassSurface));
    expect(rect.top, greaterThanOrEqualTo(8.0));
    expect(rect.bottom, lessThanOrEqualTo(600.0 - 8.0 + 0.01));
  });
}
