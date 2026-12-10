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

void main() {
  testWidgets('悬停显示提示，移出后隐藏', (tester) async {
    // Hover shows the panel, leaving hides it.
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

  testWidgets('长按显示提示，抬起后隐藏', (tester) async {
    // Long press shows the panel, releasing hides it.
    await tester.pumpWidget(_wrap(const Text('target')));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    expect(find.text('tip'), findsOneWidget);
    await gesture.up();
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
}
