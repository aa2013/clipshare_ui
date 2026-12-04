import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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
}
