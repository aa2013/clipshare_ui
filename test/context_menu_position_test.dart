import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 模拟应用外壳：标题栏占据窗口顶部，路由与 Overlay 整体下移。
/// Mimics the app shell: a title bar shifts the route and overlay down.
Widget _wrapWithTitleBar(Widget home) {
  const titleBarHeight = 35.0;
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    builder: (context, child) => Column(
      children: [
        const SizedBox(height: titleBarHeight),
        Expanded(child: child ?? const SizedBox.shrink()),
      ],
    ),
    home: home,
  );
}

void main() {
  testWidgets('上下文菜单左上角对齐全局指针位置（Overlay 下移时）', (tester) async {
    await tester.pumpWidget(
      _wrapWithTitleBar(
        Scaffold(
          body: Builder(
            builder: (context) => Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                height: 300,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onSecondaryTapDown: (details) => CContextMenuPanel.show(
                    context,
                    globalPosition: details.globalPosition,
                    entries: const [
                      CMenuEntry.item(label: 'Copy', icon: Icon(Icons.copy)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    const pointer = Offset(60, 80);
    await tester.tapAt(pointer, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byType(CContextMenuPanel));
    expect(rect.topLeft, pointer);

    await tester.tapAt(const Offset(400, 400));
    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsNothing);
  });

  testWidgets('首帧落位即最终位置，指针靠近底部时不跳动', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Scaffold(
          body: Builder(
            builder: (context) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onSecondaryTapDown: (details) => CContextMenuPanel.show(
                context,
                globalPosition: details.globalPosition,
                entries: const [
                  CMenuEntry.item(label: 'Copy', icon: Icon(Icons.copy)),
                  CMenuEntry.item(label: 'Paste', icon: Icon(Icons.content_paste)),
                  CMenuEntry.item(label: 'Select all', icon: Icon(Icons.select_all)),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    // 指针靠近测试窗口底部，首次布局若按估算尺寸定位会被翻到上方。
    const pointer = Offset(60, 580);
    await tester.tapAt(pointer, buttons: kSecondaryMouseButton);
    await tester.pump(const Duration(milliseconds: 16));
    final firstFrame = tester.getRect(find.byType(CContextMenuPanel));

    await tester.pumpAndSettle();
    final settled = tester.getRect(find.byType(CContextMenuPanel));

    // 进场动画含 -4px 位移与 0.96 缩放，首帧与终态允许少量偏差，但不应
    // 出现翻到另一侧那种上百像素的跳变。
    expect((firstFrame.top - settled.top).abs(), lessThan(12));
    expect((firstFrame.bottom - settled.bottom).abs(), lessThan(12));
    expect(settled.bottom, closeTo(pointer.dy, 0.01));
  });
}
