import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 打开带单条图标的上下文菜单。
/// Opens a context menu with one icon entry.
Future<void> _openMenu(
  WidgetTester tester, {
  required bool animate,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: CTheme.light(
        material: CMaterialConfig(
          useBlur: false,
          menuIconHoverAnimation: animate,
        ),
      ),
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );
  CContextMenuPanel.show(
    tester.element(find.byType(Scaffold)),
    globalPosition: const Offset(100, 100),
    minWidth: 0,
    entries: const [
      CMenuEntry.item(
        label: 'Copy',
        icon: Icon(Icons.copy),
        onTap: null,
      ),
    ],
  );
  await tester.pumpAndSettle();
}

Future<TestGesture> _createMouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  return gesture;
}

/// 读取菜单条目图标的当前缩放倍率。
/// Reads the current scale of the menu entry icon.
double _iconScale(WidgetTester tester) {
  final transition = tester.widget<ScaleTransition>(
    find.ancestor(of: find.byIcon(Icons.copy), matching: find.byType(ScaleTransition)),
  );
  return transition.scale.value;
}

void main() {
  testWidgets('默认关闭：悬浮条目图标不缩放', (tester) async {
    await _openMenu(tester, animate: false);
    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('Copy')));
    await tester.pump();
    expect(_iconScale(tester), 1.0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_iconScale(tester), 1.0);
  });

  testWidgets('开启后悬浮条目图标先放大再回弹归位，离开立刻复位', (tester) async {
    await _openMenu(tester, animate: true);
    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('Copy')));
    await tester.pump();
    // 约 35% 处到达最大过冲 1.12
    await tester.pump(const Duration(milliseconds: 190));
    expect(_iconScale(tester), closeTo(1.12, 0.01));
    // 动画结束后回到 1.0
    await tester.pumpAndSettle();
    expect(_iconScale(tester), closeTo(1.0, 0.01));
    // 再次进入播放、离开立刻归零
    await gesture.moveTo(const Offset(500, 500));
    await tester.pump();
    expect(_iconScale(tester), closeTo(1.0, 0.01));
  });

  testWidgets('离开时动画立即复位到 1.0', (tester) async {
    await _openMenu(tester, animate: true);
    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('Copy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_iconScale(tester), greaterThan(1.0));
    await gesture.moveTo(const Offset(500, 500));
    await tester.pump();
    expect(_iconScale(tester), 1.0);
  });
}
